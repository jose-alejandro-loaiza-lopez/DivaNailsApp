import '../entities/appointment.dart';
import 'money.dart';

Money paymentsTotal(Iterable<PaymentEntry> payments) =>
    payments.fold(Money.zero, (sum, payment) => sum + payment.amountMoney);

/// A mismatch exists only when payments were registered and they do not add
/// up to the total (including the additional charge).
bool hasPaymentMismatch({
  required double total,
  required double adicional,
  required Iterable<PaymentEntry> payments,
}) {
  final registered = payments.toList();
  if (registered.isEmpty) return false;
  final expected = Money.fromDouble(total) + Money.fromDouble(adicional);
  final actual = paymentsTotal(registered);
  return (actual - expected).cents.abs() > 1;
}
