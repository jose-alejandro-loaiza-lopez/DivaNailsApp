import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_appointment_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_client_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_manicurist_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_service_repository.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late AppDatabase database;
  late SqfliteAppointmentRepository appointments;
  late SqfliteServiceRepository services;
  late SqfliteClientRepository clients;
  late SqfliteManicuristRepository manicurists;

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    appointments = SqfliteAppointmentRepository(database);
    services = SqfliteServiceRepository(database);
    clients = SqfliteClientRepository(database);
    manicurists = SqfliteManicuristRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  Appointment appointment({
    DateTime? date,
    String time = '',
    List<ServiceEntry> serviceEntries = const [],
    int? clientId,
    String clientName = '',
    String clientPhone = '',
    int? manicuristId,
    String manicuristName = '',
    double total = 0,
  }) {
    return Appointment(
      date: date ?? DateTime(2024, 6, 1),
      time: time,
      serviceEntries: serviceEntries,
      clientId: clientId,
      clientName: clientName,
      clientPhone: clientPhone,
      manicuristId: manicuristId,
      manicuristName: manicuristName,
      totalPrice: total,
    );
  }

  test('service updates keep denormalised appointment names in sync', () async {
    final serviceId = await services.insert(
      Service(name: 'Manicure', price: 50),
    );
    await appointments.insert(
      appointment(
        serviceEntries: [
          ServiceEntry(serviceId: serviceId, name: 'Manicure', price: 50),
        ],
      ),
    );

    await services.update(
      Service(id: serviceId, name: 'Manicure premium', price: 60),
    );

    final loaded = await appointments.getByDate(DateTime(2024, 6, 1));
    expect(loaded.single.serviceEntries.single.name, 'Manicure premium');
    expect(loaded.single.serviceEntries.single.price, 50);
  });

  test('client updates and deletes preserve appointment history', () async {
    final clientId = await clients.insert(
      Client(phone: '300', name: 'Ana', lastName: 'Perez'),
    );
    final appointmentId = await appointments.insert(
      appointment(
        clientId: clientId,
        clientName: 'Ana Perez',
        clientPhone: '300',
      ),
    );

    expect(await clients.getByPhone('300'), isNotNull);
    expect(await clients.appointmentCount(clientId), 1);
    expect(await clients.appointmentCountsByClient(), {clientId: 1});

    await clients.update(
      Client(id: clientId, phone: '311', name: 'Ana Maria', lastName: 'Perez'),
    );

    var loaded = await appointments.getByDate(DateTime(2024, 6, 1));
    expect(loaded.single.clientName, 'Ana Maria Perez');
    expect(loaded.single.clientPhone, '311');

    await clients.delete(clientId);

    loaded = await appointments.getByDate(DateTime(2024, 6, 1));
    expect(loaded.single.id, appointmentId);
    expect(loaded.single.clientId, isNull);
    expect(loaded.single.clientName, 'Ana Maria Perez');
    expect(loaded.single.clientPhone, '311');
    expect(await clients.getAll(), isEmpty);
    expect(await clients.appointmentCountsByClient(), isEmpty);
  });

  test('manicurist updates and deletes preserve appointment history', () async {
    final manicuristId = await manicurists.insert(
      Manicurist(name: 'Rosa', profitPercentage: 40),
    );
    await appointments.insert(
      appointment(manicuristId: manicuristId, manicuristName: 'Rosa'),
    );

    await manicurists.update(
      Manicurist(id: manicuristId, name: 'Rosa M.', profitPercentage: 45),
    );

    var loaded = await appointments.getByDate(DateTime(2024, 6, 1));
    expect(loaded.single.manicuristName, 'Rosa M.');

    await manicurists.delete(manicuristId);

    loaded = await appointments.getByDate(DateTime(2024, 6, 1));
    expect(loaded.single.manicuristId, isNull);
    expect(loaded.single.manicuristName, 'Rosa M.');
    expect(await manicurists.getAll(), isEmpty);
  });

  test('writes normalized child rows and keeps legacy JSON in sync', () async {
    final id = await appointments.insert(
      appointment(
        serviceEntries: [
          ServiceEntry(serviceId: 1, name: 'Manicure', price: 50),
        ],
        total: 50,
      ).copyWith(payments: [PaymentEntry(method: 'nequi', amount: 40)]),
    );

    final db = await database.database;
    final serviceRows = await db.query(
      'appointment_services',
      where: 'appointment_id = ?',
      whereArgs: [id],
    );
    final paymentRows = await db.query(
      'appointment_payments',
      where: 'appointment_id = ?',
      whereArgs: [id],
    );
    final legacyRow = await db.query(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );

    expect(serviceRows, hasLength(1));
    expect(serviceRows.single['name'], 'Manicure');
    expect(paymentRows, hasLength(1));
    expect(paymentRows.single['method'], 'nequi');
    expect(legacyRow.single['service_ids'], contains('Manicure'));
    expect(legacyRow.single['payment_data'], contains('nequi'));
  });

  test('falls back to legacy JSON when normalized rows are absent', () async {
    final db = await database.database;
    await db.insert('appointments', {
      'client_name': 'Legacy',
      'service_ids': '[{"service_id":1,"name":"Viejo","price":15}]',
      'date': '2024-06-01',
      'total_price': 15.0,
      'payment_data': '[{"method":"efectivo","amount":10}]',
      'time': '10:00',
    });

    final loaded = await appointments.getByDate(DateTime(2024, 6, 1));

    expect(loaded.single.serviceEntries.single.name, 'Viejo');
    expect(loaded.single.payments.single.method, 'efectivo');
  });

  test('updating an appointment replaces its normalized child rows', () async {
    final id = await appointments.insert(
      appointment(
        serviceEntries: [
          ServiceEntry(serviceId: 1, name: 'Manicure', price: 50),
        ],
        total: 50,
      ),
    );
    final current = (await appointments.getByDate(DateTime(2024, 6, 1))).single;

    await appointments.update(
      current.copyWith(
        serviceEntries: [
          ServiceEntry(serviceId: 2, name: 'Pedicure', price: 70),
        ],
        payments: [PaymentEntry(method: 'efectivo', amount: 70)],
        totalPrice: 70,
      ),
    );

    final db = await database.database;
    final serviceRows = await db.query(
      'appointment_services',
      where: 'appointment_id = ?',
      whereArgs: [id],
    );
    expect(serviceRows, hasLength(1));
    expect(serviceRows.single['name'], 'Pedicure');
    final loaded = await appointments.getByDate(DateTime(2024, 6, 1));
    expect(loaded.single.payments.single.amount, 70);
  });

  test('appointment queries order, filter and delete correctly', () async {
    await appointments.insert(
      appointment(date: DateTime(2024, 6, 1), time: '10:00', total: 10),
    );
    await appointments.insert(
      appointment(date: DateTime(2024, 6, 1), time: '', total: 20),
    );
    await appointments.insert(
      appointment(date: DateTime(2024, 6, 1), time: '09:00', total: 30),
    );
    await appointments.insert(
      appointment(date: DateTime(2024, 6, 3), time: '09:00', total: 40),
    );

    final ordered = await appointments.getByDate(DateTime(2024, 6, 1));
    expect(ordered.map((item) => item.time).toList(), ['09:00', '10:00', '']);

    final range = await appointments.getInRange(
      DateTime(2024, 6, 1),
      DateTime(2024, 6, 1),
    );
    expect(range.length, 3);

    final id = ordered.first.id!;
    await appointments.delete(id);
    expect((await appointments.getByDate(DateTime(2024, 6, 1))).length, 2);
  });

  test('client history query returns appointments by client', () async {
    final clientId = await clients.insert(Client(name: 'Ana'));
    await appointments.insert(
      appointment(date: DateTime(2024, 6, 1), clientId: clientId),
    );
    await appointments.insert(
      appointment(date: DateTime(2024, 6, 2), clientId: clientId),
    );
    await appointments.insert(appointment(date: DateTime(2024, 6, 3)));

    final history = await appointments.getByClient(clientId);

    expect(history.length, 2);
    expect(history.every((item) => item.clientId == clientId), isTrue);
  });
}
