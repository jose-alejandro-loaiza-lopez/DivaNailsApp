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
    return value;
  }
}
