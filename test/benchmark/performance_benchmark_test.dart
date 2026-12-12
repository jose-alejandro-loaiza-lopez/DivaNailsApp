@Tags(['benchmark'])
library;

import 'package:diva_nails/application/services/report_service.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  List<Appointment> appointments(int count) {
    return List.generate(count, (index) {
      return Appointment(
        id: index + 1,
        clientName: 'Cliente $index',
        serviceEntries: [
          ServiceEntry(serviceId: 1, name: 'Manicure', price: 100),
        ],
        manicuristId: (index % 3) + 1,
        manicuristName: 'Manicurista ${(index % 3) + 1}',
        date: DateTime(2024, 1, 1),
        totalPrice: 100,
        adicional: 10,
        payments: [PaymentEntry(method: 'efectivo', amount: 110)],
        time: '10:00',
      );
    });
  }

  final manicurists = [
    Manicurist(id: 1, name: 'Uno', profitPercentage: 40),
    Manicurist(id: 2, name: 'Dos', profitPercentage: 45),
    Manicurist(id: 3, name: 'Tres', profitPercentage: 50),
  ];

  test('calculates cash stats for 10k and 100k appointments', () {
    for (final count in [10000, 100000]) {
      final data = appointments(count);
      final stopwatch = Stopwatch()..start();
      final stats = calculatePeriodStats(
        appointments: data,
        manicurists: manicurists,
      );
      stopwatch.stop();
      // ignore: avoid_print
      print('stats $count appointments: ${stopwatch.elapsedMilliseconds} ms');
      expect(stats.grossCents, count * 11000);
      expect(stats.appointmentCount, count);
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 30)));
    }
  });

  test('builds a 10k row CSV', () {
    final data = appointments(10000);
    final stopwatch = Stopwatch()..start();
    final csv = const AppointmentsCsvBuilder().build(
      appointments: data,
      services: const [],
      manicurists: manicurists,
      clients: const [],
    );
    stopwatch.stop();
    // ignore: avoid_print
    print('csv 10000 rows: ${stopwatch.elapsedMilliseconds} ms');
    expect(csv.length, greaterThan(500000));
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 30)));
  });
}
