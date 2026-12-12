// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Diva Nails';

  @override
  String get navAppointments => 'Schedule';

  @override
  String get navClients => 'Clients';

  @override
  String get navServices => 'Services';

  @override
  String get navManicurists => 'Manicurists';

  @override
  String get navCash => 'Cash';

  @override
  String get navSettings => 'Settings';

  @override
  String get appointmentsTitle => 'Schedule';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get servicesTitle => 'Services';

  @override
  String get manicuristsTitle => 'Manicurists';

  @override
  String get cashTitle => 'Cash';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonAccept => 'Accept';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonClose => 'Close';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsEnableDarkMode => 'Enable dark mode';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsColor => 'Application color';

  @override
  String get settingsRoutes => 'Paths';

  @override
  String get settingsDatabase => 'Database';

  @override
  String get settingsExportExcel => 'Excel export';

  @override
  String get settingsBackup => 'Backups';

  @override
  String get settingsRestore => 'Restore backup...';

  @override
  String get settingsDiagnostics => 'Database diagnostics';

  @override
  String get settingsVerify => 'Verify';

  @override
  String get settingsGoFix => 'Go fix it';

  @override
  String get settingsColumns => 'Record columns';

  @override
  String get settingsResetWidths => 'Reset default widths';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyAction => 'View policy';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsPurpose => 'Purpose';

  @override
  String get settingsBuiltWith => 'Built with';

  @override
  String get headerDate => 'Date';

  @override
  String get headerTime => 'Time';

  @override
  String get headerClient => 'Client';

  @override
  String get headerPhone => 'Phone';

  @override
  String get headerServices => 'Services';

  @override
  String get headerManicurist => 'Manicurist';

  @override
  String get headerDescription => 'Description';

  @override
  String get headerAdditional => 'Additional';

  @override
  String get headerPayment => 'Payment';

  @override
  String get headerPrice => 'Price';

  @override
  String get headerTotal => 'Total';

  @override
  String get headerAppointments => 'Appointments';

  @override
  String get headerBirthday => 'Birthday';

  @override
  String get headerLocation => 'Location';

  @override
  String get headerName => 'Name';

  @override
  String get headerLastName => 'Last name';

  @override
  String get headerProfitPercent => 'Profit %';

  @override
  String get hintSelectClient => 'Tap to select...';

  @override
  String get hintSelectServices => 'Tap to select...';

  @override
  String get hintAssignManicurist => 'Tap to assign...';

  @override
  String get hintConfigurePayment => 'Tap to configure...';

  @override
  String get hintSearchClients => 'Search by name, last name or phone...';

  @override
  String get hintSearchServices => 'Search services...';

  @override
  String get emptyClients => 'No clients';

  @override
  String get emptyServices => 'No services';

  @override
  String get emptyCash => 'No records in this period';

  @override
  String get emptySearch => 'No results';

  @override
  String get summaryWeek => 'Week';

  @override
  String get summaryRange => 'Range';

  @override
  String get summaryTotalGross => 'Gross total';

  @override
  String get summaryAppointments => 'Appointments';

  @override
  String get summaryGross => 'Gross';

  @override
  String get summaryProfit => 'Profit';

  @override
  String get summaryToPay => 'Total to pay';

  @override
  String get summaryBusinessProfit => 'Business profit';

  @override
  String get summaryPaymentMethods => 'Payment methods';

  @override
  String get summaryTotalPaid => 'Total paid';

  @override
  String get summaryUnpaid => 'Unpaid';

  @override
  String get summaryExportExcel => 'Export to Excel';

  @override
  String get dateFrom => 'From';

  @override
  String get dateTo => 'To';

  @override
  String get today => 'Today';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get goToday => 'Go to today';

  @override
  String get back21Days => '21 days ago';

  @override
  String get selectDate => 'Select date';

  @override
  String get paymentCash => 'Cash';

  @override
  String get commonNoBirthday => 'No birthday';

  @override
  String get commonRestore => 'Restore';

  @override
  String get viewLog => 'View log';

  @override
  String get errorLoadAppointments => 'Could not load the schedule';

  @override
  String get errorLoadRecords => 'Could not load records';

  @override
  String get tooltipDeleteAppointment => 'Delete appointment';

  @override
  String get tooltipDeleteClient => 'Delete client';

  @override
  String get tooltipDeleteService => 'Delete service';

  @override
  String get tooltipDeleteManicurist => 'Delete manicurist';

  @override
  String get selectWeekTitle => 'Select week';

  @override
  String get weekShort => 'Wk';

  @override
  String get deleteAppointmentTitle => 'Delete record';

  @override
  String deleteAppointmentQuestion(Object name) {
    return 'Delete record for \"$name\"?';
  }

  @override
  String get deleteClientTitle => 'Delete client';

  @override
  String deleteClientQuestion(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteServiceTitle => 'Delete service';

  @override
  String deleteServiceQuestion(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteManicuristTitle => 'Delete manicurist';

  @override
  String deleteManicuristQuestion(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get selectClientTitle => 'Select client';

  @override
  String get selectServicesTitle => 'Select services';

  @override
  String get selectManicuristTitle => 'Select manicurist';

  @override
  String get searchServiceHint => 'Search by service name...';

  @override
  String paymentConfigure(Object amount) {
    return 'Configure payment - $amount';
  }

  @override
  String get paymentRemaining => 'Remaining: ';

  @override
  String paymentOverpay(Object amount) {
    return 'Payment exceeds the total by $amount. It will be saved as an overpayment.';
  }

  @override
  String get birthdayTitle => 'Birthday';

  @override
  String get birthdayDay => 'Day';

  @override
  String get birthdayMonth => 'Month';

  @override
  String get birthdayInvalid =>
      'The selected date does not exist in the calendar.';

  @override
  String clientAppointmentsTitle(Object name) {
    return 'Appointments for $name';
  }

  @override
  String get noAppointments => 'No appointments registered';

  @override
  String get noServices => 'No services';

  @override
  String get changeDbTitle => 'Change database path';

  @override
  String get changeDbResetContent =>
      'The default path will be used. The application will restart to apply the changes. Continue?';

  @override
  String get changeDbContent =>
      'The application will restart to apply the changes. Continue?';

  @override
  String get resetWidthsTitle => 'Reset widths';

  @override
  String get resetWidthsContent =>
      'Saved widths will be removed and the default values will be used. Continue?';

  @override
  String get restoreBackupTitle => 'Restore backup';

  @override
  String get restoreBackupContent =>
      'The current database will be replaced by the selected backup. A safety copy will be saved first. Continue?';

  @override
  String get backupDescription =>
      'Backups are created with a consistent SQLite snapshot and verified before restoring.';

  @override
  String get backupFailed => 'The last backup failed.';

  @override
  String get diagnosticsDescription =>
      'Checks integrity_check, orphan records and problematic historical values.';

  @override
  String get privacyDescription =>
      'Offline operation, data location and security recommendations.';

  @override
  String get purposeValue => 'Nail spa service management';

  @override
  String get noPhone => 'No phone';

  @override
  String clientBirthdayShort(Object date) {
    return 'Birthday: $date';
  }

  @override
  String appointmentCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appointments',
      one: '1 appointment',
    );
    return '$_temp0';
  }

  @override
  String get privacyPolicyText =>
      'Diva Nails works completely offline and does not send data to external servers.\n\nThe database, backups and CSV files are stored locally in the configured paths. The database is not encrypted; protect the computer and limit access to those folders.\n\nTechnical failure logs are stored in the logs subfolder next to the database.\n\nSee PRIVACY.md for the full policy.';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonBrowse => 'Browse';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get devModeOn => 'Developer mode enabled';

  @override
  String get devModeOff => 'Developer mode disabled';

  @override
  String get integrityHealthy => 'No integrity errors found.';

  @override
  String get integrityProblems => 'Problems were found.';

  @override
  String get diagnosticsErrors => 'Errors';

  @override
  String get diagnosticsWarnings => 'Warnings';

  @override
  String get savedClient => 'Client saved';

  @override
  String get savedService => 'Service saved';

  @override
  String get savedManicurist => 'Manicurist saved';

  @override
  String get errorLoadClients => 'Could not load clients';

  @override
  String get errorLoadServices => 'Could not load services';

  @override
  String get errorLoadManicurists => 'Could not load manicurists';

  @override
  String get tooltipSaveClient => 'Save client';

  @override
  String get tooltipSaveService => 'Save service';

  @override
  String get unsavedChangesTitle => 'Unsaved changes';

  @override
  String get unsavedChangesContent =>
      'You have unsaved edits. Do you want to discard them and continue?';

  @override
  String viewAppointments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View $count appointments',
      one: 'View 1 appointment',
    );
    return '$_temp0';
  }

  @override
  String exportedTo(Object path) {
    return 'Exported to $path';
  }
}
