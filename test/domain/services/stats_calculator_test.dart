import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Appointment appointment({
    required double total,
    double additional = 0,
    int? manicuristId,
    List<PaymentEntry> payments = const [],
  }) {
    return Appointment(
      serviceEntries: const [],
      date: DateTime(2024, 6, 1),
      totalPrice: total,
      adicional: additional,
      manicuristId: manicuristId,
      payments: payments,
    );
  }

  test('calculates gross, manicurist pay, business profit and payments', () {
    final stats = calculatePeriodStats(
      appointments: [
        appointment(
          total: 100,
          additional: 20,
          manicuristId: 1,
          payments: [
            PaymentEntry(method: 'nequi', amount: 50),
            PaymentEntry(method: 'efectivo', amount: 20),
          ],
        ),
        appointment(
          total: 50,
          manicuristId: 1,
          payments: [PaymentEntry(method: 'efectivo', amount: 50)],
        ),
        appointment(total: 30),
      ],
      manicurists: [
        Manicurist(id: 1, name: 'Rosa', profitPercentage: 40),
        Manicurist(id: 2, name: 'Ana', profitPercentage: 30),
      ],
    );

    expect(stats.gross, 200);
    expect(stats.appointmentCount, 3);
    expect(stats.averageTicket, closeTo(66.67, 0.01));
    expect(stats.byManicurist[1]!.name, 'Rosa');
    expect(stats.byManicurist[1]!.count, 2);
    expect(stats.byManicurist[1]!.gross, 170);
    expect(stats.byManicurist[1]!.net, closeTo(68, 0.0001));
    expect(stats.manicuristPay, closeTo(68, 0.0001));
    expect(stats.businessProfit, closeTo(132, 0.0001));
    expect(stats.paymentsByMethod['nequi'], 50);
    expect(stats.paymentsByMethod['efectivo'], 70);
    expect(stats.totalPayments, 120);
    expect(stats.outstanding, closeTo(80, 0.0001));
    expect(stats.hasOutstanding, isTrue);
  });

  test('uses 40% and an unknown name for missing manicurist records', () {
    final stats = calculatePeriodStats(
      appointments: [appointment(total: 100, manicuristId: 99)],
      manicurists: const [],
    );

    expect(stats.byManicurist[99]!.name, '?');
    expect(stats.byManicurist[99]!.percentage, 40);
    expect(stats.byManicurist[99]!.net, 40);
  });

  test('ignores appointments without a manicurist in the breakdown', () {
    final stats = calculatePeriodStats(
      appointments: [appointment(total: 75)],
      manicurists: const [],
    );

    expect(stats.byManicurist, isEmpty);
    expect(stats.gross, 75);
    expect(stats.manicuristPay, 0);
    expect(stats.businessProfit, 75);
  });

  test('empty period produces zeroed values', () {
    final stats = calculatePeriodStats(
      appointments: const [],
      manicurists: const [],
    );

    expect(stats.gross, 0);
    expect(stats.appointmentCount, 0);
    expect(stats.averageTicket, 0);
    expect(stats.manicuristPay, 0);
    expect(stats.businessProfit, 0);
    expect(stats.totalPayments, 0);
    expect(stats.hasOutstanding, isFalse);
  });
}
