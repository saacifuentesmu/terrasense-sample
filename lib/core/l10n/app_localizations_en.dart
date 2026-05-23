// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TerraSense';

  @override
  String get login => 'Sign in';

  @override
  String get loginWithGoogle => 'Sign in with Google';

  @override
  String get signInCancelled => 'Sign-in cancelled';

  @override
  String get logout => 'Sign out';

  @override
  String get devices => 'Devices';

  @override
  String get settings => 'Settings';

  @override
  String get enter => 'Enter';

  @override
  String get read => 'Read';

  @override
  String get noCycles => 'No cycles';

  @override
  String cycleInfo(int number, String date, int bags) {
    return 'Cycle $number — $date ($bags bags)';
  }

  @override
  String get syncStatus => 'Sync Status';

  @override
  String get syncing => 'Syncing…';

  @override
  String get syncedJustNow => 'Synced just now';

  @override
  String syncedMinAgo(int min) {
    return 'Synced $min min ago';
  }

  @override
  String get tapToSync => 'Tap to sync';

  @override
  String pendingUploadsCount(int count) {
    return '$count pending — tap to sync';
  }

  @override
  String get cycle => 'Cycle';

  @override
  String get currentCycle => 'Current cycle';

  @override
  String get editToSwitch => 'Edit to switch';

  @override
  String get enterNewCycle => 'Enter new cycle';

  @override
  String get newCycle => 'New Cycle';

  @override
  String newCycleTitle(int number) {
    return 'New Cycle ($number)';
  }

  @override
  String switchedToCycle(int number) {
    return 'Switched to cycle $number.';
  }

  @override
  String get switchCycleTitle => 'Switch to existing cycle';

  @override
  String switchCycleBody(int number, String startDate) {
    return 'Cycle $number already exists (started $startDate). Switch to it?';
  }

  @override
  String get switchAction => 'Switch';

  @override
  String cycleCreated(int number, int bags) {
    return 'Cycle $number created ($bags bags).';
  }

  @override
  String get cycleCreateFailed => 'Failed to create cycle in cloud.';

  @override
  String get invalidCycleNumber => 'Enter a valid cycle number.';

  @override
  String get numberOfBags => 'Number of bags';

  @override
  String get required => 'Required';

  @override
  String get mustBePositive => 'Must be > 0';

  @override
  String get next => 'Next';

  @override
  String get startDate => 'Start';

  @override
  String get start => 'Start';

  @override
  String get bags => 'Bags';

  @override
  String get dayLabel => 'Day';

  @override
  String dayValue(int day) {
    return 'Day: $day';
  }

  @override
  String entryDateTime(String dateTime) {
    return 'Entry: $dateTime';
  }

  @override
  String get temperatures => 'Temperatures';

  @override
  String get roomTemp => 'Room (°C)';

  @override
  String get bag1 => 'Bag 1 (°C)';

  @override
  String get bag2 => 'Bag 2 (°C)';

  @override
  String get bag3 => 'Bag 3 (°C)';

  @override
  String get bag4 => 'Bag 4 (°C)';

  @override
  String get room => 'Room';

  @override
  String get humidity => 'Humidity (%)';

  @override
  String get co2 => 'CO₂ (ppm)';

  @override
  String get damper => 'Damper';

  @override
  String get ventilation => 'Ventilation (%)';

  @override
  String get recirculation => 'Recirculation (%)';

  @override
  String get irrigationAndObs => 'Irrigation & Observations';

  @override
  String get irrigation => 'Irrigation (L)';

  @override
  String get observations => 'Observations';

  @override
  String get save => 'Save';

  @override
  String get saveData => 'Save Data';

  @override
  String get dataSaved => 'Data saved locally.';

  @override
  String get fixErrors => 'Please fix the errors.';

  @override
  String get cancel => 'Cancel';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get ok => 'OK';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get invalidInteger => 'Invalid integer';

  @override
  String get tempRange => '10–40 °C';

  @override
  String get humidityRange => '0–100 %';

  @override
  String get co2Range => '0–5000 ppm';

  @override
  String get percentRange => '0–100 %';

  @override
  String get cannotBeNegative => 'Cannot be negative';

  @override
  String get selectCycle => 'Select a cycle above to view data.';

  @override
  String get noData => 'No data.';

  @override
  String get headersOnly => 'File only contains headers — no entries yet.';

  @override
  String get noCyclesForDevice => 'No cycles recorded for this device.';

  @override
  String noDataForCycle(int number) {
    return 'No data found for cycle $number (checked local and cloud).';
  }

  @override
  String errorReading(String detail) {
    return 'Error reading data: $detail';
  }

  @override
  String readTitle(String device) {
    return '$device — Read';
  }

  @override
  String cycleChip(int number, String date) {
    return 'Cycle $number\n$date';
  }

  @override
  String get about => 'About';

  @override
  String get account => 'Account';

  @override
  String get themeMode => 'Theme';

  @override
  String get systemTheme => 'System';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get loadingCycles => 'Loading...';

  @override
  String get errorLoadingCycles => 'Error loading cycles';

  @override
  String get colorPalette => 'Color palette';

  @override
  String get unauthorizedAccount => 'Account not authorized';
}
