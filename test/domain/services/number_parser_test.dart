import 'package:diva_nails/domain/services/number_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses dot thousands and comma decimals', () {
    expect(parseDecimal('1.500'), 1500);
    expect(parseDecimal('1.234,56'), 1234.56);
    expect(parseDecimal('100.000'), 100000);
    expect(parseDecimal('-1.500'), -1500);
    expect(parseDecimal('\$ 1.500'), 1500);
  });

  test('keeps ordinary decimal input working', () {
    expect(parseDecimal('12,5'), 12.5);
    expect(parseDecimal('12.5'), 12.5);
    expect(parseDecimal('0.500'), 0.5);
    expect(parseDecimal('1500.00'), 1500);
  });

  test('rejects malformed input', () {
    expect(parseDecimal(''), isNull);
    expect(parseDecimal('   '), isNull);
    expect(parseDecimal('abc'), isNull);
    expect(parseDecimal('1.234.56'), isNull);
    expect(parseDecimal('-'), isNull);
  });
}
