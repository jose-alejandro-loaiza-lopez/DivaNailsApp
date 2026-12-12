import 'package:diva_nails/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatPrice removes unnecessary decimals', () {
    expect(formatPrice(100), '100');
    expect(formatPrice(12.5), '12.5');
    expect(formatPrice(12.50), '12.5');
    expect(formatPrice(12.34), '12.34');
  });

  test('formatPriceWithDots uses Colombian thousand separators', () {
    expect(formatPriceWithDots(1000), '1.000');
    expect(formatPriceWithDots(1234567), '1.234.567');
    expect(formatPriceWithDots(1234.5), '1.234,5');
    expect(formatPriceWithDots(0), '0');
  });
}
