import '../entities/appointment.dart';
import '../entities/manicurist.dart';
import 'money.dart';

class ManicuristStats {
  ManicuristStats({
    required this.id,
    required this.name,
    required this.percentage,
  });

  final int id;
  final String name;
  final double percentage;
  int _grossCents = 0;
  int count = 0;

  void addGross(Money value) {
    _grossCents += value.cents;
  }

  int get grossCents => _grossCents;

  Money get grossMoney => Money.fromCents(_grossCents);

  double get gross => grossMoney.amount;

  int get netCents => (_grossCents * percentage / 100).round();

  Money get netMoney => Money.fromCents(netCents);

  double get net => netMoney.amount;
}

class PeriodStats {
  PeriodStats({
    required this.grossCents,
    required this.appointmentCount,
    required this.byManicurist,
    required Map<String, int> paymentCents,
  }) : _paymentCents = paymentCents {
    paymentsByMethod = {
      for (final entry in paymentCents.entries)
        entry.key: Money.fromCents(entry.value).amount,
    };
  }

  final int grossCents;
  final int appointmentCount;
  final Map<int, ManicuristStats> byManicurist;
  final Map<String, int> _paymentCents;

  late final Map<String, double> paymentsByMethod;

  Money get grossMoney => Money.fromCents(grossCents);

  double get gross => grossMoney.amount;

  Money get manicuristPayMoney => byManicurist.values.fold(
    Money.zero,
    (sum, stats) => sum + stats.netMoney,
  );

  double get manicuristPay => manicuristPayMoney.amount;

  Money get businessProfitMoney => grossMoney - manicuristPayMoney;

  double get businessProfit => businessProfitMoney.amount;

  int get totalPaymentsCents =>
      _paymentCents.values.fold(0, (sum, cents) => sum + cents);

  Money get totalPaymentsMoney => Money.fromCents(totalPaymentsCents);

  double get totalPayments => totalPaymentsMoney.amount;

  Money get outstandingMoney => grossMoney - totalPaymentsMoney;

  double get outstanding => outstandingMoney.amount;

  bool get hasOutstanding => outstandingMoney > const Money.fromCents(100);

  Money get averageTicketMoney => appointmentCount == 0
      ? Money.zero
      : Money.fromCents((grossCents / appointmentCount).round());

  double get averageTicket => averageTicketMoney.amount;
}

/// Pure calculation of the cash report values.
///
/// All arithmetic is done in integer cents; the UI receives doubles for
/// backward compatibility.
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

  var grossCents = 0;
  var appointmentCount = 0;
  final byManicurist = <int, ManicuristStats>{};
  final paymentCents = <String, int>{};

  for (final appointment in appointments) {
    final grandTotal = appointment.grandTotalMoney;
    grossCents += grandTotal.cents;
    appointmentCount++;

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
      stats.addGross(grandTotal);
      stats.count++;
    }

    for (final payment in appointment.payments) {
      final amount = payment.amountMoney;
      paymentCents[payment.method] =
          (paymentCents[payment.method] ?? 0) + amount.cents;
    }
  }

  return PeriodStats(
    grossCents: grossCents,
    appointmentCount: appointmentCount,
    byManicurist: byManicurist,
    paymentCents: paymentCents,
  );
}
