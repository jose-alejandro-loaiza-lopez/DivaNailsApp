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
    'El adicional no puede ser negativo':
        'Additional charge cannot be negative',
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
  };

  String translate(String message) {
    if (LocaleService.instance.locale.languageCode != 'en') return message;
    return _english[message] ?? message;
  }
}
