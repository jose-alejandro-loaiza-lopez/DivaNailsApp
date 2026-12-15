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

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceDescription.
  ///
  /// In es, this message translates to:
  /// **'Tema, idioma, color y navegación'**
  String get settingsAppearanceDescription;

  /// No description provided for @settingsNavPosition.
  ///
  /// In es, this message translates to:
  /// **'Posición de la navegación'**
  String get settingsNavPosition;

  /// No description provided for @settingsNavBottom.
  ///
  /// In es, this message translates to:
  /// **'Inferior'**
  String get settingsNavBottom;

  /// No description provided for @settingsNavSide.
  ///
  /// In es, this message translates to:
  /// **'Lateral'**
  String get settingsNavSide;

  /// No description provided for @settingsNavHelp.
  ///
  /// In es, this message translates to:
  /// **'Se aplica siempre, sin importar el ancho de la ventana.'**
  String get settingsNavHelp;

  /// No description provided for @settingsData.
  ///
  /// In es, this message translates to:
  /// **'Datos y almacenamiento'**
  String get settingsData;

  /// No description provided for @settingsDataDescription.
  ///
  /// In es, this message translates to:
  /// **'Base de datos y carpeta de exportaciones'**
  String get settingsDataDescription;

  /// No description provided for @settingsMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get settingsMaintenance;

  /// No description provided for @settingsMaintenanceDescription.
  ///
  /// In es, this message translates to:
  /// **'Copias de seguridad, diagnóstico y columnas'**
  String get settingsMaintenanceDescription;

  /// No description provided for @settingsInformation.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get settingsInformation;

  /// No description provided for @settingsInformationDescription.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y detalles de la aplicación'**
  String get settingsInformationDescription;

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
  /// **'Ubicación para exportar'**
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

  /// No description provided for @settingsErrorLog.
  ///
  /// In es, this message translates to:
  /// **'Registro de errores'**
  String get settingsErrorLog;

  /// No description provided for @settingsErrorLogDescription.
  ///
  /// In es, this message translates to:
  /// **'Historial de fallos guardado en el equipo'**
  String get settingsErrorLogDescription;

  /// No description provided for @settingsOpenLogs.
  ///
  /// In es, this message translates to:
  /// **'Abrir registro'**
  String get settingsOpenLogs;

  /// No description provided for @settingsGoFix.
  ///
  /// In es, this message translates to:
  /// **'Ir a corregir'**
  String get settingsGoFix;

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

  /// No description provided for @headerDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get headerDate;

  /// No description provided for @headerTime.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get headerTime;

  /// No description provided for @headerClient.
  ///
  /// In es, this message translates to:
  /// **'Cliente'**
  String get headerClient;

  /// No description provided for @headerPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get headerPhone;

  /// No description provided for @headerServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get headerServices;

  /// No description provided for @headerManicurist.
  ///
  /// In es, this message translates to:
  /// **'Manicurista'**
  String get headerManicurist;

  /// No description provided for @headerDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get headerDescription;

  /// No description provided for @headerAdditional.
  ///
  /// In es, this message translates to:
  /// **'Adicional'**
  String get headerAdditional;

  /// No description provided for @headerPayment.
  ///
  /// In es, this message translates to:
  /// **'Pago'**
  String get headerPayment;

  /// No description provided for @headerPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get headerPrice;

  /// No description provided for @headerTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get headerTotal;

  /// No description provided for @headerAppointments.
  ///
  /// In es, this message translates to:
  /// **'Citas'**
  String get headerAppointments;

  /// No description provided for @headerBirthday.
  ///
  /// In es, this message translates to:
  /// **'Cumpleaños'**
  String get headerBirthday;

  /// No description provided for @headerLocation.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get headerLocation;

  /// No description provided for @headerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get headerName;

  /// No description provided for @headerLastName.
  ///
  /// In es, this message translates to:
  /// **'Apellido'**
  String get headerLastName;

  /// No description provided for @headerProfitPercent.
  ///
  /// In es, this message translates to:
  /// **'Ganancia %'**
  String get headerProfitPercent;

  /// No description provided for @hintSelectClient.
  ///
  /// In es, this message translates to:
  /// **'Toca para seleccionar...'**
  String get hintSelectClient;

  /// No description provided for @hintSelectServices.
  ///
  /// In es, this message translates to:
  /// **'Toca para seleccionar...'**
  String get hintSelectServices;

  /// No description provided for @hintAssignManicurist.
  ///
  /// In es, this message translates to:
  /// **'Toca para asignar...'**
  String get hintAssignManicurist;

  /// No description provided for @hintConfigurePayment.
  ///
  /// In es, this message translates to:
  /// **'Toca para configurar...'**
  String get hintConfigurePayment;

  /// No description provided for @hintSearchClients.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, apellido o teléfono...'**
  String get hintSearchClients;

  /// No description provided for @hintSearchServices.
  ///
  /// In es, this message translates to:
  /// **'Buscar servicios...'**
  String get hintSearchServices;

  /// No description provided for @hintSearchManicurists.
  ///
  /// In es, this message translates to:
  /// **'Buscar manicuristas...'**
  String get hintSearchManicurists;

  /// No description provided for @emptyClients.
  ///
  /// In es, this message translates to:
  /// **'Sin clientes'**
  String get emptyClients;

  /// No description provided for @emptyServices.
  ///
  /// In es, this message translates to:
  /// **'Sin servicios'**
  String get emptyServices;

  /// No description provided for @emptyManicurists.
  ///
  /// In es, this message translates to:
  /// **'Sin manicuristas'**
  String get emptyManicurists;

  /// No description provided for @emptyCash.
  ///
  /// In es, this message translates to:
  /// **'Sin registros en el período'**
  String get emptyCash;

  /// No description provided for @emptySearch.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get emptySearch;

  /// No description provided for @summaryWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get summaryWeek;

  /// No description provided for @summaryRange.
  ///
  /// In es, this message translates to:
  /// **'Rango'**
  String get summaryRange;

  /// No description provided for @summaryTotalGross.
  ///
  /// In es, this message translates to:
  /// **'Total bruto'**
  String get summaryTotalGross;

  /// No description provided for @summaryAppointments.
  ///
  /// In es, this message translates to:
  /// **'Citas'**
  String get summaryAppointments;

  /// No description provided for @summaryGross.
  ///
  /// In es, this message translates to:
  /// **'Bruto'**
  String get summaryGross;

  /// No description provided for @summaryProfit.
  ///
  /// In es, this message translates to:
  /// **'Ganancia'**
  String get summaryProfit;

  /// No description provided for @summaryToPay.
  ///
  /// In es, this message translates to:
  /// **'Total a pagar'**
  String get summaryToPay;

  /// No description provided for @summaryBusinessProfit.
  ///
  /// In es, this message translates to:
  /// **'Ganancia del negocio'**
  String get summaryBusinessProfit;

  /// No description provided for @summaryPaymentMethods.
  ///
  /// In es, this message translates to:
  /// **'Medios de pago'**
  String get summaryPaymentMethods;

  /// No description provided for @summaryTotalPaid.
  ///
  /// In es, this message translates to:
  /// **'Total pagado'**
  String get summaryTotalPaid;

  /// No description provided for @summaryUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Sin pago'**
  String get summaryUnpaid;

  /// No description provided for @summaryExportExcel.
  ///
  /// In es, this message translates to:
  /// **'Exportar a Excel'**
  String get summaryExportExcel;

  /// No description provided for @cashSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen del período'**
  String get cashSummary;

  /// No description provided for @cashDistribution.
  ///
  /// In es, this message translates to:
  /// **'Cómo se reparte el ingreso'**
  String get cashDistribution;

  /// No description provided for @cashManicuristDetail.
  ///
  /// In es, this message translates to:
  /// **'Detalle por manicurista'**
  String get cashManicuristDetail;

  /// No description provided for @cashAverageTicket.
  ///
  /// In es, this message translates to:
  /// **'Ticket promedio'**
  String get cashAverageTicket;

  /// No description provided for @cashCollection.
  ///
  /// In es, this message translates to:
  /// **'Cobros del período'**
  String get cashCollection;

  /// No description provided for @cashCollected.
  ///
  /// In es, this message translates to:
  /// **'Cobrado'**
  String get cashCollected;

  /// No description provided for @cashNet.
  ///
  /// In es, this message translates to:
  /// **'Neto'**
  String get cashNet;

  /// No description provided for @cashPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get cashPending;

  /// No description provided for @cashExportDescription.
  ///
  /// In es, this message translates to:
  /// **'Descarga el detalle de las citas del período en Excel.'**
  String get cashExportDescription;

  /// No description provided for @cashNoManicurists.
  ///
  /// In es, this message translates to:
  /// **'Sin manicuristas asignadas en el período'**
  String get cashNoManicurists;

  /// No description provided for @cashPreviousWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior'**
  String get cashPreviousWeek;

  /// No description provided for @cashNextWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana siguiente'**
  String get cashNextWeek;

  /// No description provided for @cashCurrentPeriod.
  ///
  /// In es, this message translates to:
  /// **'Ir al período actual'**
  String get cashCurrentPeriod;

  /// No description provided for @dateFrom.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get dateFrom;

  /// No description provided for @dateTo.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get dateTo;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @previousDay.
  ///
  /// In es, this message translates to:
  /// **'Día anterior'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In es, this message translates to:
  /// **'Día siguiente'**
  String get nextDay;

  /// No description provided for @goToday.
  ///
  /// In es, this message translates to:
  /// **'Ir a hoy'**
  String get goToday;

  /// No description provided for @back21Days.
  ///
  /// In es, this message translates to:
  /// **'Hace 21 días'**
  String get back21Days;

  /// No description provided for @selectDate.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar fecha'**
  String get selectDate;

  /// No description provided for @paymentCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get paymentCash;

  /// No description provided for @commonNoBirthday.
  ///
  /// In es, this message translates to:
  /// **'Sin cumpleaños'**
  String get commonNoBirthday;

  /// No description provided for @commonRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get commonRestore;

  /// No description provided for @viewLog.
  ///
  /// In es, this message translates to:
  /// **'Ver registro'**
  String get viewLog;

  /// No description provided for @errorLoadAppointments.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el registro'**
  String get errorLoadAppointments;

  /// No description provided for @errorLoadRecords.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los registros'**
  String get errorLoadRecords;

  /// No description provided for @tooltipDeleteAppointment.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cita'**
  String get tooltipDeleteAppointment;

  /// No description provided for @tooltipDeleteClient.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cliente'**
  String get tooltipDeleteClient;

  /// No description provided for @tooltipDeleteService.
  ///
  /// In es, this message translates to:
  /// **'Eliminar servicio'**
  String get tooltipDeleteService;

  /// No description provided for @tooltipDeleteManicurist.
  ///
  /// In es, this message translates to:
  /// **'Eliminar manicurista'**
  String get tooltipDeleteManicurist;

  /// No description provided for @selectWeekTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar semana'**
  String get selectWeekTitle;

  /// No description provided for @weekShort.
  ///
  /// In es, this message translates to:
  /// **'Sem'**
  String get weekShort;

  /// No description provided for @deleteAppointmentTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar registro'**
  String get deleteAppointmentTitle;

  /// No description provided for @deleteAppointmentQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar registro de \"{name}\"?'**
  String deleteAppointmentQuestion(Object name);

  /// No description provided for @deleteClientTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cliente'**
  String get deleteClientTitle;

  /// No description provided for @deleteClientQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar a \"{name}\"?'**
  String deleteClientQuestion(Object name);

  /// No description provided for @deleteServiceTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar servicio'**
  String get deleteServiceTitle;

  /// No description provided for @deleteServiceQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"?'**
  String deleteServiceQuestion(Object name);

  /// No description provided for @deleteManicuristTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar manicurista'**
  String get deleteManicuristTitle;

  /// No description provided for @deleteManicuristQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar a \"{name}\"?'**
  String deleteManicuristQuestion(Object name);

  /// No description provided for @selectClientTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar cliente'**
  String get selectClientTitle;

  /// No description provided for @selectServicesTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar servicios'**
  String get selectServicesTitle;

  /// No description provided for @selectManicuristTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar manicurista'**
  String get selectManicuristTitle;

  /// No description provided for @searchServiceHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre del servicio...'**
  String get searchServiceHint;

  /// No description provided for @paymentConfigure.
  ///
  /// In es, this message translates to:
  /// **'Configurar pago - {amount}'**
  String paymentConfigure(Object amount);

  /// No description provided for @paymentRemaining.
  ///
  /// In es, this message translates to:
  /// **'Restante: '**
  String get paymentRemaining;

  /// No description provided for @paymentOverpay.
  ///
  /// In es, this message translates to:
  /// **'El pago supera el total en {amount}. Se guardará como sobrepago.'**
  String paymentOverpay(Object amount);

  /// No description provided for @birthdayTitle.
  ///
  /// In es, this message translates to:
  /// **'Cumpleaños'**
  String get birthdayTitle;

  /// No description provided for @birthdayDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get birthdayDay;

  /// No description provided for @birthdayMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get birthdayMonth;

  /// No description provided for @birthdayInvalid.
  ///
  /// In es, this message translates to:
  /// **'La fecha seleccionada no existe en el calendario.'**
  String get birthdayInvalid;

  /// No description provided for @clientAppointmentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Citas de {name}'**
  String clientAppointmentsTitle(Object name);

  /// No description provided for @noAppointments.
  ///
  /// In es, this message translates to:
  /// **'Sin citas registradas'**
  String get noAppointments;

  /// No description provided for @noServices.
  ///
  /// In es, this message translates to:
  /// **'Sin servicios'**
  String get noServices;

  /// No description provided for @changeDbTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar ruta de base de datos'**
  String get changeDbTitle;

  /// No description provided for @changeDbResetContent.
  ///
  /// In es, this message translates to:
  /// **'Se usará la ruta por defecto. La aplicación se reiniciará para aplicar los cambios. ¿Desea continuar?'**
  String get changeDbResetContent;

  /// No description provided for @changeDbContent.
  ///
  /// In es, this message translates to:
  /// **'La aplicación se reiniciará para aplicar los cambios. ¿Desea continuar?'**
  String get changeDbContent;

  /// No description provided for @resetWidthsTitle.
  ///
  /// In es, this message translates to:
  /// **'Restablecer anchos'**
  String get resetWidthsTitle;

  /// No description provided for @resetWidthsContent.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán los anchos guardados y se usarán los valores predeterminados. ¿Desea continuar?'**
  String get resetWidthsContent;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia de seguridad'**
  String get restoreBackupTitle;

  /// No description provided for @restoreBackupContent.
  ///
  /// In es, this message translates to:
  /// **'La base de datos actual se reemplazará por la copia seleccionada. Se guardará una copia de seguridad previa. ¿Desea continuar?'**
  String get restoreBackupContent;

  /// No description provided for @backupDescription.
  ///
  /// In es, this message translates to:
  /// **'Las copias se crean con una instantánea consistente de SQLite y se verifican antes de restaurarlas.'**
  String get backupDescription;

  /// No description provided for @backupFailed.
  ///
  /// In es, this message translates to:
  /// **'La última copia de seguridad falló.'**
  String get backupFailed;

  /// No description provided for @diagnosticsDescription.
  ///
  /// In es, this message translates to:
  /// **'Revisa integrity_check, registros huérfanos y valores históricos problemáticos.'**
  String get diagnosticsDescription;

  /// No description provided for @privacyDescription.
  ///
  /// In es, this message translates to:
  /// **'Funcionamiento offline, ubicación de datos y recomendaciones de seguridad.'**
  String get privacyDescription;

  /// No description provided for @purposeValue.
  ///
  /// In es, this message translates to:
  /// **'Gestión de servicios para spa de uñas'**
  String get purposeValue;

  /// No description provided for @noPhone.
  ///
  /// In es, this message translates to:
  /// **'Sin teléfono'**
  String get noPhone;

  /// No description provided for @clientBirthdayShort.
  ///
  /// In es, this message translates to:
  /// **'Cumple: {date}'**
  String clientBirthdayShort(Object date);

  /// No description provided for @appointmentCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cita} other{{count} citas}}'**
  String appointmentCount(num count);

  /// No description provided for @privacyPolicyText.
  ///
  /// In es, this message translates to:
  /// **'Diva Nails funciona completamente offline y no envía datos a servidores externos.\n\nLa base de datos, los backups y los CSV se guardan localmente en las rutas configuradas. La base de datos no está cifrada; se recomienda proteger el equipo y limitar el acceso a esas carpetas.\n\nLos registros técnicos de fallos se guardan en la subcarpeta logs junto a la base de datos.\n\nConsulta PRIVACY.md para la política completa.'**
  String get privacyPolicyText;

  /// No description provided for @commonLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando...'**
  String get commonLoading;

  /// No description provided for @commonBrowse.
  ///
  /// In es, this message translates to:
  /// **'Examinar'**
  String get commonBrowse;

  /// No description provided for @commonApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get commonApply;

  /// No description provided for @commonDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get commonDiscard;

  /// No description provided for @devModeOn.
  ///
  /// In es, this message translates to:
  /// **'Modo desarrollador activado'**
  String get devModeOn;

  /// No description provided for @devModeOff.
  ///
  /// In es, this message translates to:
  /// **'Modo desarrollador desactivado'**
  String get devModeOff;

  /// No description provided for @integrityHealthy.
  ///
  /// In es, this message translates to:
  /// **'Sin errores de integridad.'**
  String get integrityHealthy;

  /// No description provided for @integrityProblems.
  ///
  /// In es, this message translates to:
  /// **'Se encontraron problemas.'**
  String get integrityProblems;

  /// No description provided for @diagnosticsErrors.
  ///
  /// In es, this message translates to:
  /// **'Errores'**
  String get diagnosticsErrors;

  /// No description provided for @diagnosticsWarnings.
  ///
  /// In es, this message translates to:
  /// **'Advertencias'**
  String get diagnosticsWarnings;

  /// No description provided for @savedClient.
  ///
  /// In es, this message translates to:
  /// **'Cliente guardado'**
  String get savedClient;

  /// No description provided for @savedService.
  ///
  /// In es, this message translates to:
  /// **'Servicio guardado'**
  String get savedService;

  /// No description provided for @savedManicurist.
  ///
  /// In es, this message translates to:
  /// **'Manicurista guardada'**
  String get savedManicurist;

  /// No description provided for @errorLoadClients.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los clientes'**
  String get errorLoadClients;

  /// No description provided for @errorLoadServices.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los servicios'**
  String get errorLoadServices;

  /// No description provided for @errorLoadManicurists.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las manicuristas'**
  String get errorLoadManicurists;

  /// No description provided for @tooltipSaveClient.
  ///
  /// In es, this message translates to:
  /// **'Guardar cliente'**
  String get tooltipSaveClient;

  /// No description provided for @tooltipSaveService.
  ///
  /// In es, this message translates to:
  /// **'Guardar servicio'**
  String get tooltipSaveService;

  /// No description provided for @tooltipSaveManicurist.
  ///
  /// In es, this message translates to:
  /// **'Guardar manicurista'**
  String get tooltipSaveManicurist;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambios sin guardar'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesContent.
  ///
  /// In es, this message translates to:
  /// **'Hay ediciones sin guardar. ¿Deseas descartarlas y continuar?'**
  String get unsavedChangesContent;

  /// No description provided for @viewAppointments.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Ver 1 cita} other{Ver {count} citas}}'**
  String viewAppointments(num count);

  /// No description provided for @exportedTo.
  ///
  /// In es, this message translates to:
  /// **'Exportado a {path}'**
  String exportedTo(Object path);

  /// No description provided for @navExpenses.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get navExpenses;

  /// No description provided for @navIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get navIncome;

  /// No description provided for @commonAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get commonAdd;

  /// No description provided for @commonEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get commonEdit;

  /// No description provided for @commonSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get commonSave;

  /// No description provided for @commonAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get commonAll;

  /// No description provided for @commonMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get commonMonth;

  /// No description provided for @commonYear.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get commonYear;

  /// No description provided for @commonHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get commonHistory;

  /// No description provided for @commonSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get commonSearch;

  /// No description provided for @previousMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get nextMonth;

  /// No description provided for @currentMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes actual'**
  String get currentMonth;

  /// No description provided for @expensesTitle.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get expensesTitle;

  /// No description provided for @expensesFixedPaid.
  ///
  /// In es, this message translates to:
  /// **'Fijos pagados'**
  String get expensesFixedPaid;

  /// No description provided for @expensesVariableTotal.
  ///
  /// In es, this message translates to:
  /// **'Gastos variables'**
  String get expensesVariableTotal;

  /// No description provided for @expensesTotal.
  ///
  /// In es, this message translates to:
  /// **'Gasto total'**
  String get expensesTotal;

  /// No description provided for @expensesUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Próximos pagos'**
  String get expensesUpcoming;

  /// No description provided for @expensesOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencidos'**
  String get expensesOverdue;

  /// No description provided for @expensesPendingTotal.
  ///
  /// In es, this message translates to:
  /// **'Por pagar'**
  String get expensesPendingTotal;

  /// No description provided for @expensesTrend.
  ///
  /// In es, this message translates to:
  /// **'Evolución de gastos'**
  String get expensesTrend;

  /// No description provided for @expensesComposition.
  ///
  /// In es, this message translates to:
  /// **'Composición de gastos'**
  String get expensesComposition;

  /// No description provided for @expensesFixedVsVariable.
  ///
  /// In es, this message translates to:
  /// **'Fijos vs. variables'**
  String get expensesFixedVsVariable;

  /// No description provided for @expensesNoChartData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos para graficar'**
  String get expensesNoChartData;

  /// No description provided for @expensesAddFixed.
  ///
  /// In es, this message translates to:
  /// **'Gasto fijo'**
  String get expensesAddFixed;

  /// No description provided for @expensesAddVariable.
  ///
  /// In es, this message translates to:
  /// **'Gasto variable'**
  String get expensesAddVariable;

  /// No description provided for @expensesViewHistory.
  ///
  /// In es, this message translates to:
  /// **'Ver historial'**
  String get expensesViewHistory;

  /// No description provided for @expensesRecentHistory.
  ///
  /// In es, this message translates to:
  /// **'Movimientos recientes'**
  String get expensesRecentHistory;

  /// No description provided for @expensesNoHistory.
  ///
  /// In es, this message translates to:
  /// **'Sin gastos registrados en este período.'**
  String get expensesNoHistory;

  /// No description provided for @expensesNoUpcoming.
  ///
  /// In es, this message translates to:
  /// **'No hay pagos programados próximos.'**
  String get expensesNoUpcoming;

  /// No description provided for @expensesMarkPaid.
  ///
  /// In es, this message translates to:
  /// **'Marcar pagado'**
  String get expensesMarkPaid;

  /// No description provided for @expensesEditFixed.
  ///
  /// In es, this message translates to:
  /// **'Editar gasto fijo'**
  String get expensesEditFixed;

  /// No description provided for @expensesFixedListTitle.
  ///
  /// In es, this message translates to:
  /// **'Gastos fijos'**
  String get expensesFixedListTitle;

  /// No description provided for @expensesNoFixed.
  ///
  /// In es, this message translates to:
  /// **'Sin gastos fijos configurados.'**
  String get expensesNoFixed;

  /// No description provided for @expensesDeactivate.
  ///
  /// In es, this message translates to:
  /// **'Desactivar'**
  String get expensesDeactivate;

  /// No description provided for @expensesActivate.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get expensesActivate;

  /// No description provided for @expensesFixedExpense.
  ///
  /// In es, this message translates to:
  /// **'Gasto fijo'**
  String get expensesFixedExpense;

  /// No description provided for @expensesVariableExpense.
  ///
  /// In es, this message translates to:
  /// **'Gasto variable'**
  String get expensesVariableExpense;

  /// No description provided for @expensesEditVariable.
  ///
  /// In es, this message translates to:
  /// **'Editar gasto variable'**
  String get expensesEditVariable;

  /// No description provided for @expensesName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get expensesName;

  /// No description provided for @expensesDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get expensesDescription;

  /// No description provided for @expensesAmount.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get expensesAmount;

  /// No description provided for @expensesUnitPrice.
  ///
  /// In es, this message translates to:
  /// **'Valor unitario'**
  String get expensesUnitPrice;

  /// No description provided for @expensesQuantity.
  ///
  /// In es, this message translates to:
  /// **'Unidades'**
  String get expensesQuantity;

  /// No description provided for @expensesUnitsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 unidad} other{{count} unidades}}'**
  String expensesUnitsCount(int count);

  /// No description provided for @expensesDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get expensesDate;

  /// No description provided for @expensesFrequency.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia'**
  String get expensesFrequency;

  /// No description provided for @expensesWeekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get expensesWeekly;

  /// No description provided for @expensesBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Quincenal'**
  String get expensesBiweekly;

  /// No description provided for @expensesMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get expensesMonthly;

  /// No description provided for @expensesWeeklyDay.
  ///
  /// In es, this message translates to:
  /// **'Día de la semana'**
  String get expensesWeeklyDay;

  /// No description provided for @expensesFirstPayDay.
  ///
  /// In es, this message translates to:
  /// **'Primer día de pago'**
  String get expensesFirstPayDay;

  /// No description provided for @expensesSecondPayDay.
  ///
  /// In es, this message translates to:
  /// **'Segundo día de pago'**
  String get expensesSecondPayDay;

  /// No description provided for @expensesMonthlyDay.
  ///
  /// In es, this message translates to:
  /// **'Día de pago'**
  String get expensesMonthlyDay;

  /// No description provided for @expensesStartDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de inicio'**
  String get expensesStartDate;

  /// No description provided for @expensesEndDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha final (opcional)'**
  String get expensesEndDate;

  /// No description provided for @expensesActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get expensesActive;

  /// No description provided for @expensesScheduleLocked.
  ///
  /// In es, this message translates to:
  /// **'La programación no se puede cambiar porque este gasto ya tiene pagos registrados.'**
  String get expensesScheduleLocked;

  /// No description provided for @expensesPaymentTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar pago'**
  String get expensesPaymentTitle;

  /// No description provided for @expensesPaymentDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de pago'**
  String get expensesPaymentDate;

  /// No description provided for @expensesDueDate.
  ///
  /// In es, this message translates to:
  /// **'Vencimiento'**
  String get expensesDueDate;

  /// No description provided for @expensesNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get expensesNotes;

  /// No description provided for @expensesHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de gastos'**
  String get expensesHistoryTitle;

  /// No description provided for @expensesFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get expensesFilterAll;

  /// No description provided for @expensesFilterFixed.
  ///
  /// In es, this message translates to:
  /// **'Fijos'**
  String get expensesFilterFixed;

  /// No description provided for @expensesFilterVariable.
  ///
  /// In es, this message translates to:
  /// **'Variables'**
  String get expensesFilterVariable;

  /// No description provided for @expensesDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar gasto'**
  String get expensesDeleteConfirmTitle;

  /// No description provided for @expensesDeleteConfirmContent.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este gasto? Esta acción no se puede deshacer.'**
  String get expensesDeleteConfirmContent;

  /// No description provided for @expensesDeletePaymentConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar pago'**
  String get expensesDeletePaymentConfirmTitle;

  /// No description provided for @expensesDeletePaymentConfirmContent.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este pago del historial?'**
  String get expensesDeletePaymentConfirmContent;

  /// No description provided for @expensesNoResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados.'**
  String get expensesNoResults;

  /// No description provided for @expensesFixedBadge.
  ///
  /// In es, this message translates to:
  /// **'Fijo'**
  String get expensesFixedBadge;

  /// No description provided for @expensesVariableBadge.
  ///
  /// In es, this message translates to:
  /// **'Variable'**
  String get expensesVariableBadge;

  /// No description provided for @expensesSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar gasto...'**
  String get expensesSearchHint;

  /// No description provided for @expensesValidationName.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del gasto.'**
  String get expensesValidationName;

  /// No description provided for @expensesValidationAmount.
  ///
  /// In es, this message translates to:
  /// **'Escribe un valor válido.'**
  String get expensesValidationAmount;

  /// No description provided for @expensesValidationQuantity.
  ///
  /// In es, this message translates to:
  /// **'Escribe una cantidad de unidades válida (1 o más).'**
  String get expensesValidationQuantity;

  /// No description provided for @expensesValidationDays.
  ///
  /// In es, this message translates to:
  /// **'Completa los días de pago.'**
  String get expensesValidationDays;

  /// No description provided for @expensesValidationDates.
  ///
  /// In es, this message translates to:
  /// **'Revisa las fechas.'**
  String get expensesValidationDates;

  /// No description provided for @expensesWeeklyHint.
  ///
  /// In es, this message translates to:
  /// **'Se pagará cada semana.'**
  String get expensesWeeklyHint;

  /// No description provided for @expensesBiweeklyHint.
  ///
  /// In es, this message translates to:
  /// **'Se pagará dos veces al mes.'**
  String get expensesBiweeklyHint;

  /// No description provided for @expensesMonthlyHint.
  ///
  /// In es, this message translates to:
  /// **'Se pagará una vez al mes.'**
  String get expensesMonthlyHint;

  /// No description provided for @expensesDeleteFixedBlocked.
  ///
  /// In es, this message translates to:
  /// **'No se puede eliminar un gasto fijo con pagos registrados.'**
  String get expensesDeleteFixedBlocked;

  /// No description provided for @savedExpense.
  ///
  /// In es, this message translates to:
  /// **'Gasto guardado'**
  String get savedExpense;

  /// No description provided for @expensesPaymentSaved.
  ///
  /// In es, this message translates to:
  /// **'Pago registrado'**
  String get expensesPaymentSaved;

  /// No description provided for @expensesFixedDeactivated.
  ///
  /// In es, this message translates to:
  /// **'Gasto fijo desactivado'**
  String get expensesFixedDeactivated;

  /// No description provided for @errorLoadExpenses.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los gastos'**
  String get errorLoadExpenses;

  /// No description provided for @dashboardIncomeTrend.
  ///
  /// In es, this message translates to:
  /// **'Evolución de ingresos'**
  String get dashboardIncomeTrend;

  /// No description provided for @dashboardIncomeVsCollected.
  ///
  /// In es, this message translates to:
  /// **'Facturado vs. recaudado'**
  String get dashboardIncomeVsCollected;

  /// No description provided for @dashboardIncomeDistribution.
  ///
  /// In es, this message translates to:
  /// **'Distribución del ingreso'**
  String get dashboardIncomeDistribution;

  /// No description provided for @dashboardCostsDistribution.
  ///
  /// In es, this message translates to:
  /// **'Distribución de costos'**
  String get dashboardCostsDistribution;

  /// No description provided for @dashboardCollection.
  ///
  /// In es, this message translates to:
  /// **'Estado de recaudo'**
  String get dashboardCollection;

  /// No description provided for @dashboardAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get dashboardAvailable;

  /// No description provided for @dashboardDeficit.
  ///
  /// In es, this message translates to:
  /// **'Déficit'**
  String get dashboardDeficit;

  /// No description provided for @dashboardTeamByPerson.
  ///
  /// In es, this message translates to:
  /// **'Remuneración por persona'**
  String get dashboardTeamByPerson;

  /// No description provided for @dashboardPeriodSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen del período'**
  String get dashboardPeriodSummary;

  /// No description provided for @dashboardNoData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos para graficar'**
  String get dashboardNoData;

  /// No description provided for @dashboardExpenseTrend.
  ///
  /// In es, this message translates to:
  /// **'Evolución de gastos'**
  String get dashboardExpenseTrend;

  /// No description provided for @dashboardFixedVsVariable.
  ///
  /// In es, this message translates to:
  /// **'Fijos vs. variables'**
  String get dashboardFixedVsVariable;

  /// No description provided for @dashboardOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencidos'**
  String get dashboardOverdue;

  /// No description provided for @dashboardPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get dashboardPending;

  /// No description provided for @dashboardPendingTotal.
  ///
  /// In es, this message translates to:
  /// **'Por pagar'**
  String get dashboardPendingTotal;

  /// No description provided for @incomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get incomeTitle;

  /// No description provided for @incomeModeMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get incomeModeMonth;

  /// No description provided for @incomeModeRange.
  ///
  /// In es, this message translates to:
  /// **'Rango'**
  String get incomeModeRange;

  /// No description provided for @incomeMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes de ingresos'**
  String get incomeMonth;

  /// No description provided for @incomeSelectMonth.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar mes'**
  String get incomeSelectMonth;

  /// No description provided for @incomeGross.
  ///
  /// In es, this message translates to:
  /// **'Ingreso bruto'**
  String get incomeGross;

  /// No description provided for @incomeBilled.
  ///
  /// In es, this message translates to:
  /// **'Ingresos facturados'**
  String get incomeBilled;

  /// No description provided for @incomePaymentsReceived.
  ///
  /// In es, this message translates to:
  /// **'Recaudado'**
  String get incomePaymentsReceived;

  /// No description provided for @incomeReceivable.
  ///
  /// In es, this message translates to:
  /// **'Por recaudar'**
  String get incomeReceivable;

  /// No description provided for @incomeManicuristPay.
  ///
  /// In es, this message translates to:
  /// **'Remuneración del personal'**
  String get incomeManicuristPay;

  /// No description provided for @incomeStaffCompensation.
  ///
  /// In es, this message translates to:
  /// **'Remuneración del personal'**
  String get incomeStaffCompensation;

  /// No description provided for @incomeTotalCosts.
  ///
  /// In es, this message translates to:
  /// **'Total costos y gastos'**
  String get incomeTotalCosts;

  /// No description provided for @incomeServicesCount.
  ///
  /// In es, this message translates to:
  /// **'servicios'**
  String get incomeServicesCount;

  /// No description provided for @incomeMovementsCount.
  ///
  /// In es, this message translates to:
  /// **'movimientos'**
  String get incomeMovementsCount;

  /// No description provided for @incomeFixed.
  ///
  /// In es, this message translates to:
  /// **'Gastos fijos'**
  String get incomeFixed;

  /// No description provided for @incomeVariable.
  ///
  /// In es, this message translates to:
  /// **'Gastos variables'**
  String get incomeVariable;

  /// No description provided for @incomeTotalExpenses.
  ///
  /// In es, this message translates to:
  /// **'Gastos totales'**
  String get incomeTotalExpenses;

  /// No description provided for @incomeNet.
  ///
  /// In es, this message translates to:
  /// **'Ingreso neto'**
  String get incomeNet;

  /// No description provided for @incomeMargin.
  ///
  /// In es, this message translates to:
  /// **'Margen neto'**
  String get incomeMargin;

  /// No description provided for @incomeAppointments.
  ///
  /// In es, this message translates to:
  /// **'Citas'**
  String get incomeAppointments;

  /// No description provided for @incomeWithoutManicurist.
  ///
  /// In es, this message translates to:
  /// **'Citas sin manicurista'**
  String get incomeWithoutManicurist;

  /// No description provided for @incomeNoManicuristNote.
  ///
  /// In es, this message translates to:
  /// **'Hay citas sin manicurista asignada; la remuneración del personal puede no incluir todo el trabajo realizado.'**
  String get incomeNoManicuristNote;

  /// No description provided for @incomeManicuristBreakdown.
  ///
  /// In es, this message translates to:
  /// **'Remuneración del personal'**
  String get incomeManicuristBreakdown;

  /// No description provided for @incomeExpenseBreakdown.
  ///
  /// In es, this message translates to:
  /// **'Desglose de gastos'**
  String get incomeExpenseBreakdown;

  /// No description provided for @incomeFixedBreakdown.
  ///
  /// In es, this message translates to:
  /// **'Gastos fijos pagados'**
  String get incomeFixedBreakdown;

  /// No description provided for @incomeVariableBreakdown.
  ///
  /// In es, this message translates to:
  /// **'Gastos variables'**
  String get incomeVariableBreakdown;

  /// No description provided for @incomeBusinessData.
  ///
  /// In es, this message translates to:
  /// **'Datos del negocio'**
  String get incomeBusinessData;

  /// No description provided for @incomeExportPdf.
  ///
  /// In es, this message translates to:
  /// **'Exportar PDF'**
  String get incomeExportPdf;

  /// No description provided for @incomeExportXlsx.
  ///
  /// In es, this message translates to:
  /// **'Exportar Excel'**
  String get incomeExportXlsx;

  /// No description provided for @incomeXlsxExported.
  ///
  /// In es, this message translates to:
  /// **'Excel exportado a {path}'**
  String incomeXlsxExported(Object path);

  /// No description provided for @incomeXlsxSheetSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get incomeXlsxSheetSummary;

  /// No description provided for @incomeXlsxSheetIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get incomeXlsxSheetIncome;

  /// No description provided for @incomeXlsxSheetExpenses.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get incomeXlsxSheetExpenses;

  /// No description provided for @incomeXlsxSheetStaff.
  ///
  /// In es, this message translates to:
  /// **'Personal'**
  String get incomeXlsxSheetStaff;

  /// No description provided for @incomeXlsxTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get incomeXlsxTotal;

  /// No description provided for @incomeXlsxDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get incomeXlsxDate;

  /// No description provided for @incomeXlsxClient.
  ///
  /// In es, this message translates to:
  /// **'Cliente'**
  String get incomeXlsxClient;

  /// No description provided for @incomeXlsxServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get incomeXlsxServices;

  /// No description provided for @incomeXlsxStaff.
  ///
  /// In es, this message translates to:
  /// **'Personal'**
  String get incomeXlsxStaff;

  /// No description provided for @incomeXlsxType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get incomeXlsxType;

  /// No description provided for @incomeXlsxName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get incomeXlsxName;

  /// No description provided for @incomeProfileTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos del negocio'**
  String get incomeProfileTitle;

  /// No description provided for @incomeProfileRequired.
  ///
  /// In es, this message translates to:
  /// **'Completa el nombre legal, la identificación y el representante para exportar el documento.'**
  String get incomeProfileRequired;

  /// No description provided for @incomeProfileSaved.
  ///
  /// In es, this message translates to:
  /// **'Datos del negocio guardados'**
  String get incomeProfileSaved;

  /// No description provided for @incomeEmptyPeriod.
  ///
  /// In es, this message translates to:
  /// **'No hay movimientos en el período seleccionado.'**
  String get incomeEmptyPeriod;

  /// No description provided for @incomePdfExported.
  ///
  /// In es, this message translates to:
  /// **'PDF exportado a {path}'**
  String incomePdfExported(Object path);

  /// No description provided for @incomePdfTitle.
  ///
  /// In es, this message translates to:
  /// **'Certificación de ingresos y egresos'**
  String get incomePdfTitle;

  /// No description provided for @incomePdfAddressee.
  ///
  /// In es, this message translates to:
  /// **'A quien interese'**
  String get incomePdfAddressee;

  /// No description provided for @incomePdfPeriod.
  ///
  /// In es, this message translates to:
  /// **'Período'**
  String get incomePdfPeriod;

  /// No description provided for @incomePdfGenerated.
  ///
  /// In es, this message translates to:
  /// **'Generado'**
  String get incomePdfGenerated;

  /// No description provided for @incomePdfIssuedAt.
  ///
  /// In es, this message translates to:
  /// **'Lugar y fecha de expedición'**
  String get incomePdfIssuedAt;

  /// No description provided for @incomePdfIntro.
  ///
  /// In es, this message translates to:
  /// **'El suscrito representante legal de {business}, identificado con {id}, certifica que durante el período comprendido entre el {from} y el {to} el negocio registró los siguientes ingresos y egresos:'**
  String incomePdfIntro(String business, String id, String from, String to);

  /// No description provided for @incomePdfBusiness.
  ///
  /// In es, this message translates to:
  /// **'Negocio'**
  String get incomePdfBusiness;

  /// No description provided for @incomePdfConcept.
  ///
  /// In es, this message translates to:
  /// **'Concepto'**
  String get incomePdfConcept;

  /// No description provided for @incomePdfAmount.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get incomePdfAmount;

  /// No description provided for @incomePdfIncomeSection.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get incomePdfIncomeSection;

  /// No description provided for @incomePdfExpensesSection.
  ///
  /// In es, this message translates to:
  /// **'Egresos'**
  String get incomePdfExpensesSection;

  /// No description provided for @incomePdfResultSection.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get incomePdfResultSection;

  /// No description provided for @incomePdfAverageMonthly.
  ///
  /// In es, this message translates to:
  /// **'Promedio mensual de ingresos'**
  String get incomePdfAverageMonthly;

  /// No description provided for @incomePdfAmountInWords.
  ///
  /// In es, this message translates to:
  /// **'Valor en letras'**
  String get incomePdfAmountInWords;

  /// No description provided for @incomePdfEmptyPeriod.
  ///
  /// In es, this message translates to:
  /// **'No se registraron movimientos en el período.'**
  String get incomePdfEmptyPeriod;

  /// No description provided for @incomePdfTaxId.
  ///
  /// In es, this message translates to:
  /// **'NIT / Identificación'**
  String get incomePdfTaxId;

  /// No description provided for @incomePdfRepresentative.
  ///
  /// In es, this message translates to:
  /// **'Representante'**
  String get incomePdfRepresentative;

  /// No description provided for @incomePdfRepresentativeId.
  ///
  /// In es, this message translates to:
  /// **'Identificación'**
  String get incomePdfRepresentativeId;

  /// No description provided for @incomePdfAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get incomePdfAddress;

  /// No description provided for @incomePdfCity.
  ///
  /// In es, this message translates to:
  /// **'Ciudad'**
  String get incomePdfCity;

  /// No description provided for @incomePdfPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get incomePdfPhone;

  /// No description provided for @incomePdfEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get incomePdfEmail;

  /// No description provided for @incomePdfDueDate.
  ///
  /// In es, this message translates to:
  /// **'Vencimiento'**
  String get incomePdfDueDate;

  /// No description provided for @incomePdfPaidDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de pago'**
  String get incomePdfPaidDate;

  /// No description provided for @incomePdfPercentage.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje'**
  String get incomePdfPercentage;

  /// No description provided for @incomePdfDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get incomePdfDate;

  /// No description provided for @incomePdfMethodology.
  ///
  /// In es, this message translates to:
  /// **'Certificación expedida a solicitud del interesado con destino a la entidad financiera que la requiera. Las cifras provienen de los registros internos del negocio y deben ser verificadas y firmadas por el representante legal y, cuando aplique, por el contador público con tarjeta profesional vigente. El ingreso neto se calcula sobre los ingresos facturados del período; el recaudado y el saldo por recaudar se presentan por separado.'**
  String get incomePdfMethodology;

  /// No description provided for @incomePdfSignatureRepresentative.
  ///
  /// In es, this message translates to:
  /// **'Representante legal'**
  String get incomePdfSignatureRepresentative;

  /// No description provided for @incomePdfSignatureAccountant.
  ///
  /// In es, this message translates to:
  /// **'Contador público'**
  String get incomePdfSignatureAccountant;

  /// No description provided for @incomePdfAccountantName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del contador público'**
  String get incomePdfAccountantName;

  /// No description provided for @incomePdfAccountantId.
  ///
  /// In es, this message translates to:
  /// **'Cédula / Tarjeta profesional'**
  String get incomePdfAccountantId;

  /// No description provided for @incomePdfNoManicuristNote.
  ///
  /// In es, this message translates to:
  /// **'Nota: existen citas sin manicurista asignada en el período.'**
  String get incomePdfNoManicuristNote;

  /// No description provided for @incomePdfPage.
  ///
  /// In es, this message translates to:
  /// **'Página {current} de {total}'**
  String incomePdfPage(int current, int total);

  /// No description provided for @incomeLegalName.
  ///
  /// In es, this message translates to:
  /// **'Nombre legal'**
  String get incomeLegalName;

  /// No description provided for @incomeTaxId.
  ///
  /// In es, this message translates to:
  /// **'NIT / Identificación'**
  String get incomeTaxId;

  /// No description provided for @incomeRepresentativeName.
  ///
  /// In es, this message translates to:
  /// **'Representante legal'**
  String get incomeRepresentativeName;

  /// No description provided for @incomeRepresentativeId.
  ///
  /// In es, this message translates to:
  /// **'Documento del representante'**
  String get incomeRepresentativeId;

  /// No description provided for @incomeAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get incomeAddress;

  /// No description provided for @incomeCity.
  ///
  /// In es, this message translates to:
  /// **'Ciudad'**
  String get incomeCity;

  /// No description provided for @incomePhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get incomePhone;

  /// No description provided for @incomeEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get incomeEmail;

  /// No description provided for @incomeCurrency.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get incomeCurrency;

  /// No description provided for @incomeSaveBusiness.
  ///
  /// In es, this message translates to:
  /// **'Guardar datos'**
  String get incomeSaveBusiness;

  /// No description provided for @incomeRequiredFields.
  ///
  /// In es, this message translates to:
  /// **'Completa los campos obligatorios.'**
  String get incomeRequiredFields;

  /// No description provided for @incomeNoData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos para el período.'**
  String get incomeNoData;

  /// No description provided for @incomeLoading.
  ///
  /// In es, this message translates to:
  /// **'Calculando ingresos...'**
  String get incomeLoading;

  /// No description provided for @errorLoadIncome.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron calcular los ingresos'**
  String get errorLoadIncome;

  /// No description provided for @settingsSecurity.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get settingsSecurity;

  /// No description provided for @settingsSecurityDescription.
  ///
  /// In es, this message translates to:
  /// **'PIN de acceso a Caja, Gastos e Ingresos'**
  String get settingsSecurityDescription;

  /// No description provided for @settingsPinProtection.
  ///
  /// In es, this message translates to:
  /// **'Proteger Caja, Gastos e Ingresos con PIN'**
  String get settingsPinProtection;

  /// No description provided for @settingsPinProtectionDescription.
  ///
  /// In es, this message translates to:
  /// **'Se pedirá el PIN cada vez que intentes entrar en una de estas secciones.'**
  String get settingsPinProtectionDescription;

  /// No description provided for @settingsPinChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar PIN'**
  String get settingsPinChange;

  /// No description provided for @pinDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresar PIN'**
  String get pinDialogTitle;

  /// No description provided for @pinDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu PIN para acceder a esta sección.'**
  String get pinDialogMessage;

  /// No description provided for @pinFieldLabel.
  ///
  /// In es, this message translates to:
  /// **'PIN'**
  String get pinFieldLabel;

  /// No description provided for @pinShow.
  ///
  /// In es, this message translates to:
  /// **'Mostrar PIN'**
  String get pinShow;

  /// No description provided for @pinHide.
  ///
  /// In es, this message translates to:
  /// **'Ocultar PIN'**
  String get pinHide;

  /// No description provided for @pinCurrentLabel.
  ///
  /// In es, this message translates to:
  /// **'PIN actual'**
  String get pinCurrentLabel;

  /// No description provided for @pinNewLabel.
  ///
  /// In es, this message translates to:
  /// **'Nuevo PIN'**
  String get pinNewLabel;

  /// No description provided for @pinConfirmLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar PIN'**
  String get pinConfirmLabel;

  /// No description provided for @pinInvalidLength.
  ///
  /// In es, this message translates to:
  /// **'El PIN debe tener entre 4 y 6 dígitos.'**
  String get pinInvalidLength;

  /// No description provided for @pinIncorrect.
  ///
  /// In es, this message translates to:
  /// **'PIN incorrecto.'**
  String get pinIncorrect;

  /// No description provided for @pinMismatch.
  ///
  /// In es, this message translates to:
  /// **'Los PIN no coinciden.'**
  String get pinMismatch;

  /// No description provided for @pinSetTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar PIN'**
  String get pinSetTitle;

  /// No description provided for @pinSetMessage.
  ///
  /// In es, this message translates to:
  /// **'Elige un PIN de 4 a 6 dígitos.'**
  String get pinSetMessage;

  /// No description provided for @pinChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar PIN'**
  String get pinChangeTitle;

  /// No description provided for @pinChangeMessage.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu PIN actual y el nuevo PIN.'**
  String get pinChangeMessage;

  /// No description provided for @pinDisableTitle.
  ///
  /// In es, this message translates to:
  /// **'Desactivar PIN'**
  String get pinDisableTitle;

  /// No description provided for @pinDisableMessage.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu PIN actual para desactivar la protección.'**
  String get pinDisableMessage;

  /// No description provided for @pinEnabledMessage.
  ///
  /// In es, this message translates to:
  /// **'Protección con PIN activada.'**
  String get pinEnabledMessage;

  /// No description provided for @pinDisabledMessage.
  ///
  /// In es, this message translates to:
  /// **'Protección con PIN desactivada.'**
  String get pinDisabledMessage;

  /// No description provided for @pinChangedMessage.
  ///
  /// In es, this message translates to:
  /// **'PIN actualizado.'**
  String get pinChangedMessage;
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
