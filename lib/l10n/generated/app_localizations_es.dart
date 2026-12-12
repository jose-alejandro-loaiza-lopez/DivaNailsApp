// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Diva Nails';

  @override
  String get navAppointments => 'Registro';

  @override
  String get navClients => 'Clientes';

  @override
  String get navServices => 'Servicios';

  @override
  String get navManicurists => 'Manicuristas';

  @override
  String get navCash => 'Caja';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get appointmentsTitle => 'Registro';

  @override
  String get clientsTitle => 'Clientes';

  @override
  String get servicesTitle => 'Servicios';

  @override
  String get manicuristsTitle => 'Manicuristas';

  @override
  String get cashTitle => 'Caja';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonAccept => 'Aceptar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get settingsDarkMode => 'Modo oscuro';

  @override
  String get settingsEnableDarkMode => 'Activar modo oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsColor => 'Color de la aplicación';

  @override
  String get settingsRoutes => 'Rutas';

  @override
  String get settingsDatabase => 'Base de datos';

  @override
  String get settingsExportExcel => 'Exportar Excel';

  @override
  String get settingsBackup => 'Copias de seguridad';

  @override
  String get settingsRestore => 'Restaurar copia...';

  @override
  String get settingsDiagnostics => 'Diagnóstico de la base de datos';

  @override
  String get settingsVerify => 'Verificar';

  @override
  String get settingsGoFix => 'Ir a corregir';

  @override
  String get settingsColumns => 'Columnas de registros';

  @override
  String get settingsResetWidths => 'Restablecer anchos predeterminados';

  @override
  String get settingsPrivacy => 'Privacidad';

  @override
  String get settingsPrivacyAction => 'Ver política';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsName => 'Nombre';

  @override
  String get settingsVersion => 'Versión';

  @override
  String get settingsPurpose => 'Propósito';

  @override
  String get settingsBuiltWith => 'Desarrollado con';

  @override
  String get headerTime => 'Hora';

  @override
  String get headerClient => 'Cliente';

  @override
  String get headerPhone => 'Teléfono';

  @override
  String get headerServices => 'Servicios';

  @override
  String get headerManicurist => 'Manicurista';

  @override
  String get headerDescription => 'Descripción';

  @override
  String get headerAdditional => 'Adicional';

  @override
  String get headerPayment => 'Pago';

  @override
  String get headerPrice => 'Precio';

  @override
  String get headerTotal => 'Total';

  @override
  String get headerAppointments => 'Citas';

  @override
  String get headerBirthday => 'Cumpleaños';

  @override
  String get headerLocation => 'Ubicación';

  @override
  String get headerName => 'Nombre';

  @override
  String get headerLastName => 'Apellido';

  @override
  String get headerProfitPercent => 'Ganancia %';

  @override
  String get hintSelectClient => 'Toca para seleccionar...';

  @override
  String get hintSelectServices => 'Toca para seleccionar...';

  @override
  String get hintAssignManicurist => 'Toca para asignar...';

  @override
  String get hintConfigurePayment => 'Toca para configurar...';

  @override
  String get hintSearchClients => 'Buscar por nombre, apellido o teléfono...';

  @override
  String get hintSearchServices => 'Buscar servicios...';

  @override
  String get emptyClients => 'Sin clientes';

  @override
  String get emptyServices => 'Sin servicios';

  @override
  String get emptyCash => 'Sin registros en el período';

  @override
  String get emptySearch => 'Sin resultados';

  @override
  String get summaryWeek => 'Semana';

  @override
  String get summaryRange => 'Rango';

  @override
  String get summaryTotalGross => 'Total bruto';

  @override
  String get summaryAppointments => 'Citas';

  @override
  String get summaryGross => 'Bruto';

  @override
  String get summaryProfit => 'Ganancia';

  @override
  String get summaryToPay => 'Total a pagar';

  @override
  String get summaryBusinessProfit => 'Ganancia del negocio';

  @override
  String get summaryPaymentMethods => 'Medios de pago';

  @override
  String get summaryTotalPaid => 'Total pagado';

  @override
  String get summaryUnpaid => 'Sin pago';

  @override
  String get summaryExportExcel => 'Exportar a Excel';

  @override
  String get dateFrom => 'Desde';

  @override
  String get dateTo => 'Hasta';

  @override
  String get today => 'Hoy';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get goToday => 'Ir a hoy';

  @override
  String get back21Days => 'Hace 21 días';

  @override
  String get selectDate => 'Seleccionar fecha';

  @override
  String get paymentCash => 'Efectivo';

  @override
  String get commonNoBirthday => 'Sin cumpleaños';

  @override
  String get deleteAppointmentTitle => 'Eliminar registro';

  @override
  String deleteAppointmentQuestion(Object name) {
    return '¿Eliminar registro de \"$name\"?';
  }

  @override
  String get deleteClientTitle => 'Eliminar cliente';

  @override
  String deleteClientQuestion(Object name) {
    return '¿Eliminar a \"$name\"?';
  }

  @override
  String get deleteServiceTitle => 'Eliminar servicio';

  @override
  String deleteServiceQuestion(Object name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String get deleteManicuristTitle => 'Eliminar manicurista';

  @override
  String deleteManicuristQuestion(Object name) {
    return '¿Eliminar a \"$name\"?';
  }

  @override
  String get selectClientTitle => 'Seleccionar cliente';

  @override
  String get selectServicesTitle => 'Seleccionar servicios';

  @override
  String get selectManicuristTitle => 'Seleccionar manicurista';

  @override
  String get searchServiceHint => 'Buscar por nombre del servicio...';

  @override
  String paymentConfigure(Object amount) {
    return 'Configurar pago - $amount';
  }

  @override
  String get paymentRemaining => 'Restante: ';

  @override
  String paymentOverpay(Object amount) {
    return 'El pago supera el total en $amount. Se guardará como sobrepago.';
  }

  @override
  String get birthdayTitle => 'Cumpleaños';

  @override
  String get birthdayDay => 'Día';

  @override
  String get birthdayMonth => 'Mes';

  @override
  String get birthdayInvalid =>
      'La fecha seleccionada no existe en el calendario.';

  @override
  String clientAppointmentsTitle(Object name) {
    return 'Citas de $name';
  }

  @override
  String get noAppointments => 'Sin citas registradas';

  @override
  String get noServices => 'Sin servicios';
}
