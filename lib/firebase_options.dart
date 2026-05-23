// Picks dev vs prod Firebase config based on a --dart-define=FLAVOR=dev|prod
// build-time flag. Defaults to prod when FLAVOR is unset.
//
// Build commands:
//   flutter run --flavor dev  --dart-define=FLAVOR=dev
//   flutter build apk --flavor prod --dart-define=FLAVOR=prod

import 'package:firebase_core/firebase_core.dart';

import 'package:terrasense/firebase_options_dev.dart' as dev;
import 'package:terrasense/firebase_options_prod.dart' as prod;

const _flavor = String.fromEnvironment('FLAVOR', defaultValue: 'prod');

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => _flavor == 'dev'
      ? dev.DefaultFirebaseOptions.currentPlatform
      : prod.DefaultFirebaseOptions.currentPlatform;
}
