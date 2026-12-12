import '../entities/appointment.dart';

double paymentsTotal(Iterable<PaymentEntry> payments) =>
    payments.fold<double>(0, (sum, payment) => sum + payment.amount);

/// A mismatch exists only when payments were registered and they do not add
/// up to the total (including the additional charge).
bool hasPaymentMismatch({
  required double total,
  required double adicional,
  required Iterable<PaymentEntry> payments,
}) {
  final registered = payments.toList();
  if (registered.isEmpty) return false;
  return (paymentsTotal(registered) - total - adicional).abs() > 0.01;
}
