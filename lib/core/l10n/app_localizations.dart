import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'TerraSense'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get login;

  /// No description provided for @loginWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get loginWithGoogle;

  /// No description provided for @signInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in cancelled'**
  String get signInCancelled;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @enter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get enter;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @noCycles.
  ///
  /// In en, this message translates to:
  /// **'No cycles'**
  String get noCycles;

  /// No description provided for @cycleInfo.
  ///
  /// In en, this message translates to:
  /// **'Cycle {number} — {date} ({bags} bags)'**
  String cycleInfo(int number, String date, int bags);

  /// No description provided for @syncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatus;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncing;

  /// No description provided for @syncedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncedJustNow;

  /// No description provided for @syncedMinAgo.
  ///
  /// In en, this message translates to:
  /// **'Synced {min} min ago'**
  String syncedMinAgo(int min);

  /// No description provided for @tapToSync.
  ///
  /// In en, this message translates to:
  /// **'Tap to sync'**
  String get tapToSync;

  /// No description provided for @pendingUploadsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending — tap to sync'**
  String pendingUploadsCount(int count);

  /// No description provided for @cycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get cycle;

  /// No description provided for @currentCycle.
  ///
  /// In en, this message translates to:
  /// **'Current cycle'**
  String get currentCycle;

  /// No description provided for @editToSwitch.
  ///
  /// In en, this message translates to:
  /// **'Edit to switch'**
  String get editToSwitch;

  /// No description provided for @enterNewCycle.
  ///
  /// In en, this message translates to:
  /// **'Enter new cycle'**
  String get enterNewCycle;

  /// No description provided for @newCycle.
  ///
  /// In en, this message translates to:
  /// **'New Cycle'**
  String get newCycle;

  /// No description provided for @newCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'New Cycle ({number})'**
  String newCycleTitle(int number);

  /// No description provided for @switchedToCycle.
  ///
  /// In en, this message translates to:
  /// **'Switched to cycle {number}.'**
  String switchedToCycle(int number);

  /// No description provided for @switchCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to existing cycle'**
  String get switchCycleTitle;

  /// No description provided for @switchCycleBody.
  ///
  /// In en, this message translates to:
  /// **'Cycle {number} already exists (started {startDate}). Switch to it?'**
  String switchCycleBody(int number, String startDate);

  /// No description provided for @switchAction.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchAction;

  /// No description provided for @cycleCreated.
  ///
  /// In en, this message translates to:
  /// **'Cycle {number} created ({bags} bags).'**
  String cycleCreated(int number, int bags);

  /// No description provided for @cycleCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create cycle in cloud.'**
  String get cycleCreateFailed;

  /// No description provided for @invalidCycleNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid cycle number.'**
  String get invalidCycleNumber;

  /// No description provided for @numberOfBags.
  ///
  /// In en, this message translates to:
  /// **'Number of bags'**
  String get numberOfBags;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @mustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Must be > 0'**
  String get mustBePositive;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startDate;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @bags.
  ///
  /// In en, this message translates to:
  /// **'Bags'**
  String get bags;

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayLabel;

  /// No description provided for @dayValue.
  ///
  /// In en, this message translates to:
  /// **'Day: {day}'**
  String dayValue(int day);

  /// No description provided for @entryDateTime.
  ///
  /// In en, this message translates to:
  /// **'Entry: {dateTime}'**
  String entryDateTime(String dateTime);

  /// No description provided for @temperatures.
  ///
  /// In en, this message translates to:
  /// **'Temperatures'**
  String get temperatures;

  /// No description provided for @roomTemp.
  ///
  /// In en, this message translates to:
  /// **'Room (°C)'**
  String get roomTemp;

  /// No description provided for @bag1.
  ///
  /// In en, this message translates to:
  /// **'Bag 1 (°C)'**
  String get bag1;

  /// No description provided for @bag2.
  ///
  /// In en, this message translates to:
  /// **'Bag 2 (°C)'**
  String get bag2;

  /// No description provided for @bag3.
  ///
  /// In en, this message translates to:
  /// **'Bag 3 (°C)'**
  String get bag3;

  /// No description provided for @bag4.
  ///
  /// In en, this message translates to:
  /// **'Bag 4 (°C)'**
  String get bag4;

  /// No description provided for @room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get room;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity (%)'**
  String get humidity;

  /// No description provided for @co2.
  ///
  /// In en, this message translates to:
  /// **'CO₂ (ppm)'**
  String get co2;

  /// No description provided for @damper.
  ///
  /// In en, this message translates to:
  /// **'Damper'**
  String get damper;

  /// No description provided for @ventilation.
  ///
  /// In en, this message translates to:
  /// **'Ventilation (%)'**
  String get ventilation;

  /// No description provided for @recirculation.
  ///
  /// In en, this message translates to:
  /// **'Recirculation (%)'**
  String get recirculation;

  /// No description provided for @irrigationAndObs.
  ///
  /// In en, this message translates to:
  /// **'Irrigation & Observations'**
  String get irrigationAndObs;

  /// No description provided for @irrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation (L)'**
  String get irrigation;

  /// No description provided for @observations.
  ///
  /// In en, this message translates to:
  /// **'Observations'**
  String get observations;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveData.
  ///
  /// In en, this message translates to:
  /// **'Save Data'**
  String get saveData;

  /// No description provided for @dataSaved.
  ///
  /// In en, this message translates to:
  /// **'Data saved locally.'**
  String get dataSaved;

  /// No description provided for @fixErrors.
  ///
  /// In en, this message translates to:
  /// **'Please fix the errors.'**
  String get fixErrors;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get invalidNumber;

  /// No description provided for @invalidInteger.
  ///
  /// In en, this message translates to:
  /// **'Invalid integer'**
  String get invalidInteger;

  /// No description provided for @tempRange.
  ///
  /// In en, this message translates to:
  /// **'10–40 °C'**
  String get tempRange;

  /// No description provided for @humidityRange.
  ///
  /// In en, this message translates to:
  /// **'0–100 %'**
  String get humidityRange;

  /// No description provided for @co2Range.
  ///
  /// In en, this message translates to:
  /// **'0–5000 ppm'**
  String get co2Range;

  /// No description provided for @percentRange.
  ///
  /// In en, this message translates to:
  /// **'0–100 %'**
  String get percentRange;

  /// No description provided for @cannotBeNegative.
  ///
  /// In en, this message translates to:
  /// **'Cannot be negative'**
  String get cannotBeNegative;

  /// No description provided for @selectCycle.
  ///
  /// In en, this message translates to:
  /// **'Select a cycle above to view data.'**
  String get selectCycle;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data.'**
  String get noData;

  /// No description provided for @headersOnly.
  ///
  /// In en, this message translates to:
  /// **'File only contains headers — no entries yet.'**
  String get headersOnly;

  /// No description provided for @noCyclesForDevice.
  ///
  /// In en, this message translates to:
  /// **'No cycles recorded for this device.'**
  String get noCyclesForDevice;

  /// No description provided for @noDataForCycle.
  ///
  /// In en, this message translates to:
  /// **'No data found for cycle {number} (checked local and cloud).'**
  String noDataForCycle(int number);

  /// No description provided for @errorReading.
  ///
  /// In en, this message translates to:
  /// **'Error reading data: {detail}'**
  String errorReading(String detail);

  /// No description provided for @readTitle.
  ///
  /// In en, this message translates to:
  /// **'{device} — Read'**
  String readTitle(String device);

  /// No description provided for @cycleChip.
  ///
  /// In en, this message translates to:
  /// **'Cycle {number}\n{date}'**
  String cycleChip(int number, String date);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeMode;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @loadingCycles.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingCycles;

  /// No description provided for @errorLoadingCycles.
  ///
  /// In en, this message translates to:
  /// **'Error loading cycles'**
  String get errorLoadingCycles;

  /// No description provided for @colorPalette.
  ///
  /// In en, this message translates to:
  /// **'Color palette'**
  String get colorPalette;

  /// No description provided for @unauthorizedAccount.
  ///
  /// In en, this message translates to:
  /// **'Account not authorized'**
  String get unauthorizedAccount;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
