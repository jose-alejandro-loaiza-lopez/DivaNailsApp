import 'dart:io';

import 'package:diva_nails/application/services/report_service.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  Appointment appointment({
    required DateTime date,
    required String time,
    required List<ServiceEntry> services,
    int? clientId,
    int? manicuristId,
    String clientName = 'Ana',
    String clientPhone = '300',
    String manicuristName = 'Rosa',
    double total = 100,
    double additional = 0,
    String description = '',
    List<PaymentEntry> payments = const [],
  }) {
    return Appointment(
      serviceEntries: services,
      date: date,
      time: time,
      clientId: clientId,
      clientName: clientName,
      clientPhone: clientPhone,
      manicuristId: manicuristId,
      manicuristName: manicuristName,
      totalPrice: total,
      adicional: additional,
      descripcion: description,
      payments: payments,
    );
  }

  test('builds a sorted Excel-compatible CSV with payment differences', () {
    const builder = AppointmentsCsvBuilder();
    final csv = builder.build(
      appointments: [
        appointment(
          date: DateTime(2024, 6, 2),
          time: '09:00',
          services: [ServiceEntry(serviceId: 1, name: 'Old', price: 50)],
          clientId: 1,
          manicuristId: 1,
          total: 100,
          additional: 10,
          description: 'Diseño',
          payments: [PaymentEntry(method: 'nequi', amount: 100)],
        ),
        appointment(
          date: DateTime(2024, 6, 1),
          time: '',
          services: [ServiceEntry(serviceId: 99, name: 'Otro', price: 20)],
          clientName: 'Maria',
          total: 20,
        ),
      ],
      services: [Service(id: 1, name: 'Manicure', price: 50)],
      manicurists: [Manicurist(id: 1, name: 'Rosa')],
      clients: [Client(id: 1, name: 'Ana', phone: '311')],
    );

    final lines = csv.split('\n').where((line) => line.isNotEmpty).toList();
    expect(lines.first, startsWith('\uFEFFFecha;Hora;Cliente'));
    expect(lines.length, 3);
    expect(lines[1], contains('1/6/2024;;Maria;300;Otro (\$20);'));
    expect(lines[2], contains('2/6/2024;09:00;Ana;311;'));
    expect(lines[2], contains('Manicure (\$50)'));
    expect(lines[2], contains('Rosa;Diseño;'));
    expect(lines[2], contains('Nequi (\$100) | Diferencia: \$10'));
    expect(lines[2], contains('\$110'));
  });

  test('uses -- when no payment was registered', () {
    final csv = const AppointmentsCsvBuilder().build(
      appointments: [
        appointment(
          date: DateTime(2024, 6, 1),
          time: '08:00',
          services: const [],
          payments: const [],
        ),
      ],
      services: const [],
      manicurists: const [],
      clients: const [],
    );

    expect(csv, contains(';--;\$100'));
  });

  test('escapes separators, quotes, newlines and spreadsheet formulas', () {
    final csv = const AppointmentsCsvBuilder().build(
      appointments: [
        appointment(
          date: DateTime(2024, 6, 1),
          time: '08:00',
          services: [
            ServiceEntry(serviceId: 1, name: 'Corte; "especial"', price: 10),
          ],
          clientName: '=SUM(1;2)',
          clientPhone: '+57;300',
          description: 'Linea 1\nLinea 2; "x"',
          total: 10,
        ),
      ],
      services: const [],
      manicurists: const [],
      clients: const [],
    );

    expect(csv, contains('"\'=SUM(1;2)"'));
    expect(csv, contains('"Corte; ""especial"" (\$10)"'));
    expect(csv, contains('"Linea 1\nLinea 2; ""x"""'));
    expect(csv, contains('"\'+57;300"'));
  });

  test('uses a localized header when provided', () {
    final csv = const AppointmentsCsvBuilder().build(
      appointments: [
        appointment(
          date: DateTime(2024, 6, 1),
          time: '08:00',
          services: const [],
        ),
      ],
      services: const [],
      manicurists: const [],
      clients: const [],
      header:
          'Date;Time;Client;Phone;Services;Manicurist;Description;'
          'Additional;Payment;Total',
    );

    expect(csv, startsWith('\uFEFFDate;Time;Client'));
  });

  test('writes the file using the configured clock and range', () async {
    final directory = await Directory.systemTemp.createTemp('diva_report_');
    addTearDown(() async {
      if (await directory.exists()) await directory.delete(recursive: true);
    });
    final service = ReportService(clock: () => DateTime(2024, 6, 10, 12, 30));

    final file = await service.exportCsv(
      directory: directory.path,
      from: DateTime(2024, 6, 1),
      to: DateTime(2024, 6, 7),
      appointments: [
        appointment(
          date: DateTime(2024, 6, 1),
          time: '08:00',
          services: const [],
        ),
      ],
      services: const [],
      manicurists: const [],
      clients: const [],
    );

    expect(await file.exists(), isTrue);
    expect(
      file.uri.pathSegments.last,
      'DivaNails_20240601-20240607_20240610_123000.csv',
    );
    expect(await file.readAsString(), contains('Fecha;Hora'));
    final bytes = await file.readAsBytes();
    expect(bytes.take(3).toList(), [0xEF, 0xBB, 0xBF]);
  });
}
