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
/// import 'generated/app_localizations.dart';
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

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Diva Nails'**
  String get appTitle;

  /// No description provided for @navAppointments.
  ///
  /// In es, this message translates to:
  /// **'Registro'**
  String get navAppointments;

  /// No description provided for @navClients.
  ///
  /// In es, this message translates to:
  /// **'Clientes'**
  String get navClients;

  /// No description provided for @navServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get navServices;

  /// No description provided for @navManicurists.
  ///
  /// In es, this message translates to:
  /// **'Manicuristas'**
  String get navManicurists;

  /// No description provided for @navCash.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get navCash;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @appointmentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Registro'**
  String get appointmentsTitle;

  /// No description provided for @clientsTitle.
  ///
  /// In es, this message translates to:
  /// **'Clientes'**
  String get clientsTitle;

  /// No description provided for @servicesTitle.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get servicesTitle;

  /// No description provided for @manicuristsTitle.
  ///
  /// In es, this message translates to:
  /// **'Manicuristas'**
  String get manicuristsTitle;

  /// No description provided for @cashTitle.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get cashTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @commonRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonAccept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get commonAccept;

  /// No description provided for @commonDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get commonDelete;

  /// No description provided for @commonClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get commonClose;

  /// No description provided for @settingsDarkMode.
  ///
  /// In es, this message translates to:
  /// **'Modo oscuro'**
  String get settingsDarkMode;

  /// No description provided for @settingsEnableDarkMode.
  ///
  /// In es, this message translates to:
  /// **'Activar modo oscuro'**
  String get settingsEnableDarkMode;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsColor.
  ///
  /// In es, this message translates to:
  /// **'Color de la aplicación'**
  String get settingsColor;

  /// No description provided for @settingsRoutes.
  ///
  /// In es, this message translates to:
  /// **'Rutas'**
  String get settingsRoutes;

  /// No description provided for @settingsDatabase.
  ///
  /// In es, this message translates to:
  /// **'Base de datos'**
  String get settingsDatabase;

  /// No description provided for @settingsExportExcel.
  ///
  /// In es, this message translates to:
  /// **'Exportar Excel'**
  String get settingsExportExcel;

  /// No description provided for @settingsBackup.
  ///
  /// In es, this message translates to:
  /// **'Copias de seguridad'**
  String get settingsBackup;

  /// No description provided for @settingsRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia...'**
  String get settingsRestore;

  /// No description provided for @settingsDiagnostics.
  ///
  /// In es, this message translates to:
  /// **'Diagnóstico de la base de datos'**
  String get settingsDiagnostics;

  /// No description provided for @settingsVerify.
  ///
  /// In es, this message translates to:
  /// **'Verificar'**
  String get settingsVerify;

  /// No description provided for @settingsColumns.
  ///
  /// In es, this message translates to:
  /// **'Columnas de registros'**
  String get settingsColumns;

  /// No description provided for @settingsResetWidths.
  ///
  /// In es, this message translates to:
  /// **'Restablecer anchos predeterminados'**
  String get settingsResetWidths;

  /// No description provided for @settingsPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyAction.
  ///
  /// In es, this message translates to:
  /// **'Ver política'**
  String get settingsPrivacyAction;

  /// No description provided for @settingsAbout.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get settingsAbout;

  /// No description provided for @settingsName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get settingsName;

  /// No description provided for @settingsVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get settingsVersion;

  /// No description provided for @settingsPurpose.
  ///
  /// In es, this message translates to:
  /// **'Propósito'**
  String get settingsPurpose;

  /// No description provided for @settingsBuiltWith.
  ///
  /// In es, this message translates to:
  /// **'Desarrollado con'**
  String get settingsBuiltWith;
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
