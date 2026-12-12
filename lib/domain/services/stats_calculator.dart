import '../entities/appointment.dart';
import '../entities/manicurist.dart';

class ManicuristStats {
  ManicuristStats({
    required this.id,
    required this.name,
    required this.percentage,
  });

  final int id;
  final String name;
  final double percentage;
  double gross = 0;
  int count = 0;

  double get net => gross * percentage / 100;
}

class PeriodStats {
  PeriodStats({
    required this.gross,
    required this.byManicurist,
    required this.paymentsByMethod,
  });

  final double gross;
  final Map<int, ManicuristStats> byManicurist;
  final Map<String, double> paymentsByMethod;

  double get manicuristPay =>
      byManicurist.values.fold<double>(0, (sum, stats) => sum + stats.net);

  double get businessProfit => gross - manicuristPay;

  double get totalPayments =>
      paymentsByMethod.values.fold<double>(0, (sum, amount) => sum + amount);

  double get outstanding => gross - totalPayments;

  bool get hasOutstanding => outstanding > 1;

  int get appointmentCount =>
      byManicurist.values.fold<int>(0, (sum, stats) => sum + stats.count);
}

/// Pure calculation of the cash report values.
///
/// Extracted from the UI so it can be covered by unit tests and reused by
/// any future report.
PeriodStats calculatePeriodStats({
  required Iterable<Appointment> appointments,
  required Iterable<Manicurist> manicurists,
}) {
  final manicuristsById = <int, Manicurist>{};
  for (final manicurist in manicurists) {
    if (manicurist.id != null) {
      manicuristsById[manicurist.id!] = manicurist;
    }
  }

  var gross = 0.0;
  final byManicurist = <int, ManicuristStats>{};
  final paymentsByMethod = <String, double>{};

  for (final appointment in appointments) {
    gross += appointment.grandTotal;

    final manicuristId = appointment.manicuristId;
    if (manicuristId != null) {
      final manicurist = manicuristsById[manicuristId];
      final stats = byManicurist.putIfAbsent(
        manicuristId,
        () => ManicuristStats(
          id: manicuristId,
          name: manicurist?.name ?? '?',
          percentage: manicurist?.profitPercentage ?? 40.0,
        ),
      );
      stats.gross += appointment.grandTotal;
      stats.count++;
    }

    for (final payment in appointment.payments) {
      paymentsByMethod[payment.method] =
          (paymentsByMethod[payment.method] ?? 0) + payment.amount;
    }
  }

  return PeriodStats(
    gross: gross,
    byManicurist: byManicurist,
    paymentsByMethod: paymentsByMethod,
  );
}
