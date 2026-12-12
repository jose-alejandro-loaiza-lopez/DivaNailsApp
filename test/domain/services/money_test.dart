import 'package:diva_nails/domain/services/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rounds doubles to cents safely', () {
    expect(Money.fromDouble(0.1).cents, 10);
    expect(Money.fromDouble(0.1 + 0.2).cents, 30);
    expect(Money.fromDouble(12.345).cents, 1235);
    expect(Money.fromDouble(-1.004).cents, -100);
  });

  test('parses user input with comma or dot', () {
    expect(Money.tryParse('12,5')!.cents, 1250);
    expect(Money.tryParse(' 10 ')!.cents, 1000);
    expect(Money.tryParse(''), isNull);
    expect(Money.tryParse('abc'), isNull);
  });

  test('adds, subtracts, multiplies and compares in cents', () {
    final a = Money.fromCents(1000);
    final b = Money.fromCents(255);

    expect((a + b).cents, 1255);
    expect((a - b).cents, 745);
    expect((a * 0.4).cents, 400);
    expect((-a).cents, -1000);
    expect(a > b, isTrue);
    expect(a >= Money.fromCents(1000), isTrue);
    expect(b < a, isTrue);
    expect(a.compareTo(b), greaterThan(0));
  });

  test('exposes amount and equality', () {
    final value = Money.fromCents(1299);

    expect(value.amount, 12.99);
    expect(value.isZero, isFalse);
    expect(value.isNegative, isFalse);
    expect(value, const Money.fromCents(1299));
    expect(value.hashCode, const Money.fromCents(1299).hashCode);
  });
}
