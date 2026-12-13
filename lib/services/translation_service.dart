import 'locale_service.dart';

/// Translates dynamic messages that originate outside a BuildContext.
class TranslationService {
  TranslationService._();

  static final TranslationService instance = TranslationService._();

  static const Map<String, String> _english = {
    'El nombre es obligatorio': 'Name is required',
    'El teléfono solo debe contener números': 'Phone must contain only numbers',
    'El nombre del servicio es obligatorio': 'Service name is required',
    'El precio debe ser un número válido mayor a 0':
        'Price must be a valid number greater than 0',
    'El adicional debe ser un número válido':
        'Additional charge must be a valid number',
    'El pago debe ser un número válido': 'Payment must be a valid number',
    'Los pagos no pueden ser negativos': 'Payments cannot be negative',
    'La ganancia debe ser un número válido':
        'Profit percentage must be a valid number',
    'La ganancia debe estar entre 0 y 100':
        'Profit percentage must be between 0 and 100',
    'El nombre de la manicurista es obligatorio': 'Manicurist name is required',
    'No se puede repetir el mismo servicio en una cita':
        'The same service cannot be added twice to an appointment',
    'Cliente guardado': 'Client saved',
    'Servicio guardado': 'Service saved',
    'Manicurista guardada': 'Manicurist saved',
    'Eliminado correctamente': 'Deleted successfully',
    'La ruta no existe': 'Path does not exist',
    'La carpeta no existe o no tiene permisos de escritura':
        'The folder does not exist or is not writable',
    'La copia seleccionada no existe': 'The selected backup does not exist',
    'Selecciona una copia distinta a la base de datos actual':
        'Select a backup different from the current database',
    'La copia de seguridad no superó la verificación':
        'The backup failed verification',
    'La última copia de seguridad falló.': 'The last backup failed.',
    'Falló la copia de seguridad. Revisa Ajustes > Copias de seguridad.':
        'Backup failed. Check Settings > Backups.',
    'No se pudo cargar el registro': 'Could not load the schedule',
    'No se pudieron cargar los clientes': 'Could not load clients',
    'No se pudieron cargar los servicios': 'Could not load services',
    'No se pudieron cargar las manicuristas': 'Could not load manicurists',
    'No se pudieron cargar los registros': 'Could not load records',
    'Ocurrió un error inesperado. Toca para copiar el detalle.':
        'An unexpected error occurred. Tap to copy the details.',
    'Error copiado al portapapeles': 'Error copied to clipboard',
    'El nombre del gasto es obligatorio': 'Expense name is required',
    'El valor del gasto no puede ser negativo':
        'Expense amount cannot be negative',
    'La fecha final no puede ser anterior a la inicial':
        'End date cannot be before start date',
    'Selecciona el día de pago semanal': 'Select the weekly pay day',
    'Configura dos días de pago quincenales diferentes':
        'Configure two different biweekly pay days',
    'Selecciona el día de pago mensual': 'Select the monthly pay day',
    'Ya existe un pago para esta fecha':
        'A payment already exists for this date',
    'No se puede eliminar un gasto fijo con pagos registrados':
        'A fixed expense with registered payments cannot be deleted',
    'El gasto fijo aún no está guardado':
        'The fixed expense has not been saved yet',
    'El gasto ya no existe': 'The expense no longer exists',
    'El nombre legal es obligatorio': 'Legal name is required',
    'El NIT o identificación es obligatorio': 'Tax ID is required',
    'El nombre del representante es obligatorio':
        'Representative name is required',
    'El correo no es válido': 'The email is not valid',
  };

  static final Map<RegExp, String Function(String)> _dynamicPatterns = {
    RegExp(r'^(\d+) citas con client_id huérfano$'): (count) =>
        '$count appointments with orphan client_id',
    RegExp(r'^(\d+) citas con manicurista huérfana$'): (count) =>
        '$count appointments with orphan manicurist',
    RegExp(r'^(\d+) servicios normalizados huérfanos$'): (count) =>
        '$count orphan normalized services',
    RegExp(r'^(\d+) pagos normalizados huérfanos$'): (count) =>
        '$count orphan normalized payments',
    RegExp(r'^(\d+) pagos fijos huérfanos$'): (count) =>
        '$count orphan fixed-expense payments',
    RegExp(
      r'^(\d+) gastos fijos tienen una programación incompleta$',
    ): (count) =>
        '$count fixed expenses have an incomplete schedule',
    RegExp(
      r'^(\d+) servicios duplicados detectados en citas históricas$',
    ): (count) =>
        '$count duplicate services detected in historical appointments',
    RegExp(r'^sin resultado$'): (_) => 'no result',
  };

  String translate(String message) {
    if (LocaleService.instance.locale.languageCode != 'en') return message;
    final exact = _english[message];
    if (exact != null) return exact;
    for (final entry in _dynamicPatterns.entries) {
      final match = entry.key.firstMatch(message);
      if (match == null) continue;
      return entry.value(match.groupCount >= 1 ? match.group(1) ?? '' : '');
    }
    return message;
  }
}
