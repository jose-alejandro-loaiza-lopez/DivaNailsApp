import 'package:diva_nails/domain/services/number_parser.dart';
import 'package:diva_nails/domain/services/text_normalizer.dart';
import 'package:diva_nails/domain/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseDecimal', () {
    test('accepts dots, commas and empty values', () {
      expect(parseDecimal('12.5'), 12.5);
      expect(parseDecimal('12,5'), 12.5);
      expect(parseDecimal(' 10 '), 10);
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('abc'), isNull);
    });
  });

  group('capitalizeWords', () {
    test('normalizes word casing and keeps spacing', () {
      expect(capitalizeWords('ANA maria'), 'Ana Maria');
      expect(capitalizeWords('  jose  '), '  Jose  ');
      expect(capitalizeWords(''), '');
    });
  });

  group('client validation', () {
    test('requires a name', () {
      expect(
        () => InputValidators.requireClientName('  '),
        throwsA(
          isA<ValidationException>().having(
            (error) => error.message,
            'message',
            'El nombre es obligatorio',
          ),
        ),
      );
      expect(InputValidators.requireClientName('  Ana '), 'Ana');
    });

    test('accepts typical phone characters and rejects letters', () {
      expect(() => InputValidators.validatePhone(''), returnsNormally);
      expect(
        () => InputValidators.validatePhone('+57 (300) 111-2222'),
        returnsNormally,
      );
      expect(
        () => InputValidators.validatePhone('abc'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('service validation', () {
    test('requires a name and a positive price', () {
      expect(
        () => InputValidators.requireServiceName(''),
        throwsA(isA<ValidationException>()),
      );
      expect(InputValidators.requireServicePrice('15,5'), 15.5);
      expect(
        () => InputValidators.requireServicePrice('0'),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => InputValidators.requireServicePrice('nope'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('appointment validation', () {
    test('additional may be blank or zero but not negative', () {
      expect(InputValidators.parseAdditional(''), 0);
      expect(InputValidators.parseAdditional('0'), 0);
      expect(InputValidators.parseAdditional('12,5'), 12.5);
      expect(
        () => InputValidators.parseAdditional('-1'),
        throwsA(
          isA<ValidationException>().having(
            (error) => error.message,
            'message',
            'El adicional no puede ser negativo',
          ),
        ),
      );
      expect(
        () => InputValidators.parseAdditional('abc'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('payments may be blank but not negative', () {
      expect(InputValidators.parsePaymentAmount(''), isNull);
      expect(InputValidators.parsePaymentAmount('0'), 0);
      expect(InputValidators.parsePaymentAmount('25,5'), 25.5);
      expect(
        () => InputValidators.parsePaymentAmount('-5'),
        throwsA(
          isA<ValidationException>().having(
            (error) => error.message,
            'message',
            'Los pagos no pueden ser negativos',
          ),
        ),
      );
      expect(
        () => InputValidators.parsePaymentAmount('abc'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('manicurist validation', () {
    test('defaults profitability to 40 and rejects malformed values', () {
      expect(InputValidators.requireManicuristName(' Rosa '), 'Rosa');
      expect(InputValidators.requireProfitPercentage(''), 40);
      expect(InputValidators.requireProfitPercentage('35,5'), 35.5);
      expect(InputValidators.requireProfitPercentage('100'), 100);
      expect(
        () => InputValidators.requireProfitPercentage('x'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects percentages outside 0..100', () {
      expect(
        () => InputValidators.requireProfitPercentage('-1'),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => InputValidators.requireProfitPercentage('100.1'),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
