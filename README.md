# TerraSense v2

> Shared as a code sample. Firebase project IDs, API keys, signing keys, and client data have been redacted. Use `.env.example` and the `google-services.json.example` files as templates if you want to run the app against your own Firebase project.

IoT farm monitoring companion app by **Seekio**, built with Flutter. It's the app
half of the **TerraSense IoT** system — the nRF52840 sensor mesh, firmware, and
gateway live in a separate repo (`terrasense-iot`), decoupled behind a versioned
data contract.

Structured as a **starting point** for IoT companion apps: product-specific values (device names, counts, IDs, Firestore collections, CSV schema) are centralised in `app_constants.dart`. Reusing this for a new product is a rebrand + Firestore schema migration, not a translation — the data shape itself ships in Spanish (`ciclos`, `bolsas`, `Día`, `T Sala`, …) and any new product should define its own schema rather than reuse these names.

## Stack

| Layer | Choice |
|-------|--------|
| State management | Riverpod |
| Navigation | GoRouter (auth-aware redirects) |
| Data models | Freezed + json_serializable |
| Backend | Firebase (Auth, Firestore, Storage, App Check, Crashlytics) |
| Telemetry | Sentry (errors + breadcrumbs, alongside Crashlytics) |
| Sync | Custom offline-first engine (connectivity-driven) |
| Localization | ARB files (EN + ES, auto-detected from OS) |
| Theming | Material 3 with selectable color palettes |
| Linting | very_good_analysis |
| Testing | mocktail + fake_cloud_firestore |
| CI | GitHub Actions (lint, test, build) |

## Setup

```bash
flutter pub get

# Create .env file
cp .env.example .env

flutter run --flavor dev --dart-define=FLAVOR=dev
```

> Freezed/json_serializable output is committed, so codegen is **not** required
> to run the app. Only re-run it after changing a model:
> `dart run build_runner build --delete-conflicting-outputs`

### Flavors

The app ships two Android product flavors on the `env` dimension (see
`android/app/build.gradle.kts`): **`dev`** (app ID `io.seekio.terrasense.dev`)
and **`prod`** (`io.seekio.terrasense`). With flavors declared, Gradle never
produces a plain `app-debug.apk` — so **every `flutter run`/`flutter build`
command must pass `--flavor`**, or the tool fails with *"Gradle build failed to
produce an .apk file."*

Pair it with `--dart-define=FLAVOR=<dev|prod>`: that flag selects the Firebase
config in `lib/firebase_options.dart` (defaults to **prod** when unset). Keep
the two in sync, or a `dev` build will talk to the prod Firebase project.

```bash
flutter run --flavor dev  --dart-define=FLAVOR=dev   # dev
flutter run --flavor prod --dart-define=FLAVOR=prod  # prod
```

### Firebase

1. Create a Firebase project with Auth, Firestore, and Storage enabled
2. Add your Android app and download `google-services.json` → `android/app/`
3. Add SHA-1 fingerprint (for Google Sign-In) and SHA-256 (for App Check)
4. Copy the three `lib/firebase_options*.example.dart` templates to their
   non-example names (`firebase_options.dart`, `firebase_options_dev.dart`,
   `firebase_options_prod.dart`) and fill in your project's keys. These three
   are gitignored — never commit real keys. Use `flutterfire configure` to
   generate the `_dev` and `_prod` contents.

```bash
cp lib/firebase_options.example.dart      lib/firebase_options.dart
cp lib/firebase_options_dev.example.dart  lib/firebase_options_dev.dart
cp lib/firebase_options_prod.example.dart lib/firebase_options_prod.dart
```

## Project Structure

```
lib/
├── main.dart                    # Firebase init, Crashlytics, App Check
├── app.dart                     # MaterialApp.router + ProviderScope
├── core/
│   ├── constants/               # AppConstants — all product config here
│   ├── config/                  # Env vars, Firebase options
│   ├── router/                  # GoRouter + auth redirects
│   ├── theme/                   # Color palettes, theme provider
│   ├── l10n/                    # ARB files (EN + ES)
│   └── utils/                   # Logger, error handler, extensions
└── features/
    ├── auth/                    # Google Sign-In
    ├── devices/                 # Device list, data entry, data reader
    ├── sync/                    # Offline-first sync engine
    └── settings/                # Palette picker, about, sign out
```

## Backend architecture (Ports & Adapters)

The backend lives behind interfaces so a product can target any backend
(Firebase, REST, Azure, AWS) by writing one adapter and flipping one config
value — consumers never change. See [`../BACKEND_PORTS.md`](../BACKEND_PORTS.md)
for the full pattern.

- **Ports** (interfaces): `lib/core/backend/ports/`
- **Adapters** (impls): `lib/core/backend/adapters/` — `FirebaseAuthProvider`
  (default) + `RestAuthProvider` (stub)
- **Composition root**: `lib/core/backend/backend_providers.dart` — the
  `authProvider` Riverpod provider selects the adapter from `AppConstants.backend.auth`
- **Switch backend**: set `AppConstants.backend.auth` (`Backend.firebase | Backend.rest`)

The **auth** path is the reference implementation (screens, router, and settings
all depend on the `AuthProvider` port — no `firebase_auth` import outside the
adapter). `DataStore`, `FileStore`, and `DevicePairing` ports follow the same
shape (not yet extracted).

## Customizing for a New Product

All product-specific values live in **one file**: `lib/core/constants/app_constants.dart`.

| What | Constant | Example |
|------|----------|---------|
| App name | `appName` | `'TerraSense'` |
| Company | `companyName` | `'Seekio'` |
| App ID | `appId` | `'io.seekio.terrasense'` |
| Device count | `defaultDeviceCount` | `9` |
| Device names | `deviceName(i)` | `'Iglú $i'` |
| Device IDs | `deviceId(i)` | `'iglu_$i'` |
| Firestore collection | `firestoreDevicesCollection` | `'igloos'` |
| Storage paths | `storagePath(...)` | `'igloos/.../ciclos/N.csv'` |
| CSV headers | `csvHeaders` | `['Día', 'T Sala', ...]` |
| CSV filenames | `csvFileName(...)` | `'Iglú_1_Ciclo_1314.csv'` |

### Full rebrand checklist

1. **`lib/core/constants/app_constants.dart`** — update all product values
2. **`pubspec.yaml`** — change `name` and `description`
3. **`android/app/build.gradle.kts`** — change `namespace` and `applicationId`
4. **`android/app/src/main/AndroidManifest.xml`** — change `android:label`
5. **Rename Android Kotlin package dir** to match new app ID
6. **`ios/Runner/Info.plist`** — change `CFBundleDisplayName` and `CFBundleName`
7. **`ios/Runner.xcodeproj/project.pbxproj`** — change `PRODUCT_BUNDLE_IDENTIFIER`
8. Replace `assets/images/icon.png` and `logo.png`, then run `dart run flutter_launcher_icons`
9. Set up new Firebase project, download `google-services.json`, run `flutterfire configure`
10. Update ARB files in `lib/core/l10n/` for your domain vocabulary
11. Update Dart imports:
    ```bash
    find lib test -name '*.dart' -exec sed -i 's/package:terrasense/package:yourapp/g' {} +
    ```
12. Verify:
    ```bash
    flutter clean && flutter pub get
    dart run build_runner build --delete-conflicting-outputs
    flutter run --flavor dev --dart-define=FLAVOR=dev
    ```

### To change the data model (CSV columns)

1. Update `csvHeaders` in `app_constants.dart`
2. Update the data entry form in `device_detail_screen.dart`
3. Update column rendering in `data_read_screen.dart`

## Sync Strategy

Designed for environments with intermittent connectivity (e.g., farm buildings with thick walls):

- **Upload**: queued in SharedPreferences, flushed immediately after data entry or on connectivity restored
- **Download**: checks Firebase Storage metadata timestamps, downloads only when remote is newer
- **Startup optimization**: single Firestore summary doc (`meta/latest`) — 1 read instead of N
- **Offline-safe**: skips cleanly when offline, no noisy failures

## Telemetry (Sentry)

Sentry runs alongside Firebase Crashlytics — Crashlytics catches native
crashes; Sentry adds breadcrumbs, structured event capture, and a richer UI
for non-fatal errors.

- **Disabled by default**: if `SENTRY_DSN` in `.env` is empty, Sentry is
  skipped at startup. Debug builds also skip it regardless.
- **Free tier** is sufficient for a small team (5K errors / 10K perf events
  per month, 30-day retention).
- **To enable**: create a Flutter project at https://sentry.io/, copy the
  DSN into `.env` as `SENTRY_DSN=...`, and rebuild.

## Auth & Authorization

- **Authentication**: Google Sign-In via Firebase Auth
- **Authorization**: after sign-in, the app verifies Firestore access with a test read. Unauthorized accounts are signed out automatically and shown an error message. Only accounts allowed by Firestore security rules can use the app.

## Building an APK for Testers

### Debug APK (quick, no signing required)

```bash
flutter build apk --debug --flavor prod --dart-define=FLAVOR=prod
```

Output: `build/app/outputs/flutter-apk/app-prod-debug.apk`
(use `--flavor dev --dart-define=FLAVOR=dev` for `app-dev-debug.apk`)

### Release APK (optimized, smaller)

The release build is currently signed with debug keys (suitable for internal testing):

```bash
flutter build apk --release --flavor prod --dart-define=FLAVOR=prod
```

Output: `build/app/outputs/flutter-apk/app-prod-release.apk`

### Distributing to testers

1. Build the APK (debug or release)
2. Send the `.apk` file to testers (email, Drive, etc.)
3. Testers install it on their Android device (must enable "Install from unknown sources")
4. The tester's Google account must be authorized in Firestore security rules

> **Note**: For Play Store distribution, configure a proper signing key in
> `android/app/build.gradle.kts` under `signingConfigs`.

## CI

GitHub Actions (`.github/workflows/ci.yml`): analyze → test → build on PR and push to `main`.

## Quick Reference: Files to Touch

| What | File(s) |
|------|---------|
| All product config | `lib/core/constants/app_constants.dart` |
| Color palettes | `lib/core/theme/app_palette.dart` |
| All UI strings | `lib/core/l10n/app_en.arb`, `app_es.arb` |
| Environment secrets | `.env` |
| Android app ID | `android/app/build.gradle.kts` |
| iOS bundle ID | `ios/Runner.xcodeproj/project.pbxproj` |
| Firebase config | `lib/firebase_options*.dart` (copy from `*.example.dart`, gitignored) |
| Routes | `lib/core/router/app_router.dart` |
| Features | `lib/features/` (add/remove feature folders) |
