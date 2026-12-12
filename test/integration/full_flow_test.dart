import 'dart:io';

import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  test('client, appointment, cash report and CSV work together', () async {
    final database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    final container = AppContainer(database: database);
    final directory = await Directory.systemTemp.createTemp('diva_flow_');
    addTearDown(() async {
      await database.close();
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    await container.catalog.create(name: 'Manicure', priceInput: '50');
    final service = (await container.catalog.loadSorted()).single;

    await container.clients.create(
      phone: '300',
      name: 'Ana',
      lastName: 'Perez',
      birthDay: 4,
      birthMonth: 7,
    );
    final client = (await container.clients.loadSorted()).single;

    await container.manicurists.save(name: 'Rosa', profitInput: '40');
    final manicurist = (await container.manicurists.load()).single;

    final date = DateTime(2024, 6, 1);
    final saved = await container.schedule.save(
      Appointment(
        clientId: client.id,
        clientName: client.fullName,
        clientPhone: client.phone,
        serviceEntries: [
          ServiceEntry(
            serviceId: service.id!,
            name: service.name,
            price: service.price,
          ),
        ],
        manicuristId: manicurist.id,
        manicuristName: manicurist.name,
        date: date,
        totalPrice: 50,
        payments: [PaymentEntry(method: 'nequi', amount: 50)],
        time: '09:00',
        adicional: 10,
        descripcion: 'Demo',
      ),
    );

    final day = await container.schedule.loadDay(date);
    expect(day.appointments.single.id, saved.id);
    expect(day.appointments.single.serviceEntries.single.name, 'Manicure');
    expect(day.appointmentCounts[client.id], 1);

    final snapshot = await container.stats.load(date, date);
    expect(snapshot.stats.gross, 60);
    expect(snapshot.stats.totalPayments, 50);
    expect(snapshot.stats.outstanding, 10);

    final file = await container.reports.exportCsv(
      directory: directory.path,
      from: date,
      to: date,
      appointments: snapshot.appointments,
      services: snapshot.services,
      manicurists: snapshot.manicurists,
      clients: snapshot.clients,
    );
    expect(await file.exists(), isTrue);
    final csv = await file.readAsString();
    expect(csv, contains('Ana Perez'));
    expect(csv, contains('Manicure'));
    expect(csv, contains('Rosa'));

    await container.schedule.delete(saved.id!);
    expect((await container.schedule.loadDay(date)).appointments, isEmpty);
  });
}
