/// Immutable money value stored in cents.
///
/// The database keeps using `REAL` for backward compatibility, but arithmetic
/// inside the application is performed with integer cents to avoid cumulative
/// floating-point errors.
class Money implements Comparable<Money> {
  const Money.fromCents(this.cents);

  factory Money.fromDouble(double amount) =>
      Money.fromCents((amount * 100).round());

  static const Money zero = Money.fromCents(0);

  static Money? tryParse(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    return value == null ? null : Money.fromDouble(value);
  }

  final int cents;

  double get amount => cents / 100;

  bool get isZero => cents == 0;

  bool get isNegative => cents < 0;

  Money operator +(Money other) => Money.fromCents(cents + other.cents);

  Money operator -(Money other) => Money.fromCents(cents - other.cents);

  Money operator -() => Money.fromCents(-cents);

  Money operator *(num factor) => Money.fromCents((cents * factor).round());

  bool operator >(Money other) => cents > other.cents;

  bool operator >=(Money other) => cents >= other.cents;

  bool operator <(Money other) => cents < other.cents;

  bool operator <=(Money other) => cents <= other.cents;

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  bool operator ==(Object other) => other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => 'Money(${amount.toStringAsFixed(2)})';
}
