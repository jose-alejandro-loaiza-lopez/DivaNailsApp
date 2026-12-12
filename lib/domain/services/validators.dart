import 'number_parser.dart';

/// Raised when user input does not satisfy a business rule.
class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class InputValidators {
  static final RegExp _phonePattern = RegExp(r'^[\d\s\-()+]+$');

  static String requireClientName(String name) {
    if (name.trim().isEmpty) {
      throw const ValidationException('El nombre es obligatorio');
    }
    return name.trim();
  }

  static void validatePhone(String phone) {
    if (phone.isNotEmpty && !_phonePattern.hasMatch(phone)) {
      throw const ValidationException('El teléfono solo debe contener números');
    }
  }

  static String requireServiceName(String name) {
    if (name.trim().isEmpty) {
      throw const ValidationException('El nombre del servicio es obligatorio');
    }
    return name.trim();
  }

  static double requireServicePrice(String input) {
    final price = parseDecimal(input);
    if (price == null || price <= 0) {
      throw const ValidationException(
        'El precio debe ser un número válido mayor a 0',
      );
    }
    return price;
  }

  /// Additional charges may be blank (interpreted as zero) but cannot be
  /// negative.
  static double parseAdditional(String input) {
    if (input.trim().isEmpty) return 0;
    final value = parseDecimal(input);
    if (value == null) {
      throw const ValidationException('El adicional debe ser un número válido');
    }
    if (value < 0) {
      throw const ValidationException('El adicional no puede ser negativo');
    }
    return value;
  }

  /// Payment inputs may be blank. Negative payments are rejected; overpayments
  /// are validated by the UI warning and are allowed by policy.
  static double? parsePaymentAmount(String input) {
    if (input.trim().isEmpty) return null;
    final value = parseDecimal(input);
    if (value == null) {
      throw const ValidationException('El pago debe ser un número válido');
    }
    if (value < 0) {
      throw const ValidationException('Los pagos no pueden ser negativos');
    }
    return value;
  }

  static String requireManicuristName(String name) {
    if (name.trim().isEmpty) {
      throw const ValidationException(
        'El nombre de la manicurista es obligatorio',
      );
    }
    return name.trim();
  }

  static double requireProfitPercentage(String input) {
    if (input.trim().isEmpty) return 40.0;
    final value = parseDecimal(input);
    if (value == null) {
      throw const ValidationException('La ganancia debe ser un número válido');
    }
    if (value < 0 || value > 100) {
      throw const ValidationException('La ganancia debe estar entre 0 y 100');
    }
    return value;
  }
}
