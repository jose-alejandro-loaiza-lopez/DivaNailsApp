import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_integrity_service.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late AppDatabase database;
  late DatabaseIntegrityService service;

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    service = DatabaseIntegrityService(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('detects orphan records and duplicate services', () async {
    final db = await database.database;
    await db.insert('appointments', {
      'client_id': 999,
      'date': '2024-06-01',
      'total_price': 0,
    });
    await db.insert('appointment_services', {
      'appointment_id': 999,
      'service_id': 1,
      'name': 'Huérfano',
      'price': 10,
    });
    for (var i = 0; i < 2; i++) {
      await db.insert('appointment_services', {
        'appointment_id': 1,
        'service_id': 2,
        'name': 'Duplicado',
        'price': 10,
      });
    }

    final report = await service.check();

    expect(report.integrityStatus, 'ok');
    expect(report.isHealthy, isFalse);
    expect(report.errors, contains(contains('client_id huérfano')));
    expect(
      report.errors,
      contains(contains('servicios normalizados huérfanos')),
    );
    expect(report.warnings, contains(contains('servicios duplicados')));
  });

  test(
    'database triggers block negative service prices and payments',
    () async {
      final db = await database.database;

      await expectLater(
        db.insert('appointment_services', {
          'appointment_id': 1,
          'service_id': 1,
          'name': 'Negativo',
          'price': -1,
        }),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        db.insert('appointment_payments', {
          'appointment_id': 1,
          'method': 'efectivo',
          'amount': -1,
        }),
        throwsA(isA<DatabaseException>()),
      );
    },
  );

  test('allows negative additional values and does not report them', () async {
    final db = await database.database;

    await db.insert('appointments', {
      'date': '2024-06-01',
      'total_price': 100,
      'adicional': -15,
    });

    final report = await service.check();

    expect(report.integrityStatus, 'ok');
    expect(report.isHealthy, isTrue);
    expect(report.warnings, isEmpty);
  });
}
