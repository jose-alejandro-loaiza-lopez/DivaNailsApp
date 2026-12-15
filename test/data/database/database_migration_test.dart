import 'dart:io';

import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/database/database_schema.dart';
import 'package:diva_nails/data/repositories/sqflite_client_repository.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late String databasePath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('diva_migration_');
    databasePath = '${tempDir.path}/diva_nails.db';
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('migrates a v2 database preserving all business data', () async {
    await _createLegacyDatabase(databasePath);

    final database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(databasePath),
    );
    addTearDown(database.close);

    final db = await database.database;
    final clientColumns = await db.rawQuery('PRAGMA table_info(clients)');
    expect(
      clientColumns.map((column) => column['name']).toSet(),
      containsAll([
        'id',
        'phone',
        'name',
        'last_name',
        'birth_day',
        'birth_month',
        'location',
      ]),
    );

    final clients = await db.query('clients');
    expect(clients, hasLength(1));
    expect(clients.single['name'], 'Ana');
    expect(clients.single['phone'], '300 111 2222');
    expect(clients.single['last_name'], '');
    expect(clients.single['birth_day'], 4);
    expect(clients.single['birth_month'], 7);
    expect(clients.single['location'], 'Calle 1');

    final appointments = await db.query('appointments');
    expect(appointments, hasLength(1));
    expect(appointments.single['client_name'], 'Ana');
    expect(appointments.single['total_price'], 50.0);

    final appointmentColumns = await db.rawQuery(
      'PRAGMA table_info(appointments)',
    );
    final appointmentColumnNames = appointmentColumns
        .map((column) => column['name'] as String)
        .toSet();
    expect(appointmentColumnNames, isNot(contains('service_ids')));
    expect(appointmentColumnNames, isNot(contains('payment_data')));
    expect(
      await db.rawQuery('PRAGMA user_version').then((rows) {
        return rows.first.values.first;
      }),
      8,
    );

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    expect(
      tables.map((row) => row['name']).toSet(),
      containsAll([
        'fixed_expenses',
        'fixed_expense_payments',
        'variable_expenses',
        'business_profile',
      ]),
    );

    final normalizedServices = await db.query('appointment_services');
    expect(normalizedServices, hasLength(1));
    expect(normalizedServices.single['appointment_id'], 1);
    expect(normalizedServices.single['service_id'], 1);
    expect(normalizedServices.single['name'], 'Manicure');
    expect(normalizedServices.single['price'], 50.0);

    final normalizedPayments = await db.query('appointment_payments');
    expect(normalizedPayments, hasLength(1));
    expect(normalizedPayments.single['appointment_id'], 1);
    expect(normalizedPayments.single['method'], 'nequi');
    expect(normalizedPayments.single['amount'], 50.0);

    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    expect(
      indexes.map((row) => row['name']).toSet(),
      containsAll([
        'idx_appointments_date',
        'idx_appointments_client',
        'idx_appointments_manicurist',
      ]),
    );
  });

  test(
    'upgrades a v6 database to the current version without losing data',
    () async {
      final first = AppDatabase(
        factory: databaseFactoryFfi,
        pathResolver: StaticDatabasePathResolver(databasePath),
      );
      final firstDb = await first.database;
      await firstDb.insert('clients', {'phone': '300', 'name': 'Ana'});
      await first.close();

      final raw = await databaseFactoryFfi.openDatabase(databasePath);
      await raw.execute('DROP TABLE IF EXISTS fixed_expense_payments');
      await raw.execute('DROP TABLE IF EXISTS fixed_expenses');
      await raw.execute('DROP TABLE IF EXISTS variable_expenses');
      await raw.execute('DROP TABLE IF EXISTS business_profile');
      await raw.execute('PRAGMA user_version = 6');
      await raw.close();

      final upgraded = AppDatabase(
        factory: databaseFactoryFfi,
        pathResolver: StaticDatabasePathResolver(databasePath),
      );
      addTearDown(upgraded.close);
      final db = await upgraded.database;

      expect(
        (await db.rawQuery('PRAGMA user_version')).single.values.single,
        8,
      );
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      expect(
        tables.map((row) => row['name']).toSet(),
        containsAll([
          'fixed_expenses',
          'fixed_expense_payments',
          'variable_expenses',
          'business_profile',
        ]),
      );
      expect((await db.query('clients')).single['name'], 'Ana');
      final variableColumns = await db.rawQuery(
        'PRAGMA table_info(variable_expenses)',
      );
      expect(
        variableColumns.map((column) => column['name']),
        contains('quantity'),
      );
    },
  );

  test('upgrades a v7 database adding quantity with default one', () async {
    final seed = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 7,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE variable_expenses (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '',
              amount_cents INTEGER NOT NULL DEFAULT 0 CHECK(amount_cents >= 0),
              spent_on TEXT NOT NULL,
              created_at TEXT,
              updated_at TEXT
            )
          ''');
          await db.insert('variable_expenses', {
            'name': 'Esmaltes',
            'description': 'Insumos',
            'amount_cents': 80000,
            'spent_on': '2024-06-10',
          });
        },
      ),
    );
    await seed.close();

    final database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(databasePath),
    );
    addTearDown(database.close);
    final db = await database.database;

    expect((await db.rawQuery('PRAGMA user_version')).single.values.single, 8);
    final rows = await db.query('variable_expenses');
    expect(rows, hasLength(1));
    expect(rows.single['name'], 'Esmaltes');
    expect(rows.single['amount_cents'], 80000);
    expect(rows.single['quantity'], 1);
    await db.insert('variable_expenses', {
      'name': 'Base',
      'amount_cents': 13000,
      'quantity': 2,
      'spent_on': '2024-06-11',
    });
    expect(
      (await db.query(
        'variable_expenses',
        where: "name = 'Base'",
      )).single['quantity'],
      2,
    );
    await expectLater(
      db.insert('variable_expenses', {
        'name': 'Invalido',
        'amount_cents': 13000,
        'quantity': 0,
        'spent_on': '2024-06-11',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test(
    'opening a v5 database removes the old negative-additional triggers',
    () async {
      final seed = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 5,
          onCreate: DatabaseSchema.create,
        ),
      );
      await seed.execute('''
      CREATE TRIGGER trg_appointments_insert_non_negative_adicional
      BEFORE INSERT ON appointments
      WHEN NEW.adicional < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointments.adicional must be >= 0');
      END
    ''');
      await seed.execute('''
      CREATE TRIGGER trg_appointments_update_non_negative_adicional
      BEFORE UPDATE ON appointments
      WHEN NEW.adicional < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointments.adicional must be >= 0');
      END
    ''');
      await seed.close();

      final database = AppDatabase(
        factory: databaseFactoryFfi,
        pathResolver: StaticDatabasePathResolver(databasePath),
      );
      addTearDown(database.close);
      final db = await database.database;

      await db.insert('appointments', {
        'date': '2024-06-01',
        'total_price': 100,
        'adicional': -15,
      });

      final rows = await db.query('appointments');
      expect(rows.single['adicional'], -15.0);
      final triggers = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'trigger' "
        "AND name LIKE '%adicional%'",
      );
      expect(triggers, isEmpty);
    },
  );

  test('reopening a current database keeps its data', () async {
    final first = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(databasePath),
    );
    final repository = SqfliteClientRepository(first);
    final id = await repository.insert(
      Client(phone: '300', name: 'Maria', lastName: 'Gomez'),
    );
    await first.close();

    final second = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(databasePath),
    );
    addTearDown(second.close);
    final clients = await SqfliteClientRepository(second).getAll();

    expect(clients, hasLength(1));
    expect(clients.single.id, id);
    expect(clients.single.fullName, 'Maria Gomez');
  });

  test('recovers a migration that was interrupted before the rename', () async {
    await _createInterruptedMigrationDatabase(databasePath);

    final database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(databasePath),
    );
    addTearDown(database.close);
    final db = await database.database;

    final clients = await db.query('clients');
    expect(clients, hasLength(1));
    expect(clients.single['name'], 'Ana');
    expect(clients.single['last_name'], 'Perez');

    final pending = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'clients_new'",
    );
    expect(pending, isEmpty);
  });
}

Future<void> _createLegacyDatabase(String path) async {
  final db = await databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE services (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            price REAL NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            client_name TEXT DEFAULT '',
            client_id INTEGER,
            client_phone TEXT DEFAULT '',
            service_ids TEXT NOT NULL,
            manicurist_id INTEGER,
            manicurist_name TEXT DEFAULT '',
            date TEXT NOT NULL,
            total_price REAL NOT NULL,
            payment_data TEXT DEFAULT '[]',
            time TEXT DEFAULT '',
            adicional REAL DEFAULT 0.0,
            descripcion TEXT DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE manicurists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            profit_percentage REAL DEFAULT 40.0
          )
        ''');
        // Legacy `clients` table: no last_name and no phone default.
        await db.execute('''
          CREATE TABLE clients (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            phone TEXT NOT NULL,
            name TEXT NOT NULL,
            birth_day INTEGER,
            birth_month INTEGER,
            location TEXT DEFAULT ''
          )
        ''');
        await db.insert('clients', {
          'id': 1,
          'phone': '300 111 2222',
          'name': 'Ana',
          'birth_day': 4,
          'birth_month': 7,
          'location': 'Calle 1',
        });
        await db.insert('appointments', {
          'client_name': 'Ana',
          'client_id': 1,
          'client_phone': '300 111 2222',
          'service_ids': '[{"service_id":1,"name":"Manicure","price":50}]',
          'date': '2024-06-01',
          'total_price': 50.0,
          'payment_data': '[{"method":"nequi","amount":50}]',
        });
      },
    ),
  );
  await db.close();
}

Future<void> _createInterruptedMigrationDatabase(String path) async {
  final db = await databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE services (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            price REAL NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            client_name TEXT DEFAULT '',
            client_id INTEGER,
            client_phone TEXT DEFAULT '',
            service_ids TEXT NOT NULL,
            manicurist_id INTEGER,
            manicurist_name TEXT DEFAULT '',
            date TEXT NOT NULL,
            total_price REAL NOT NULL,
            payment_data TEXT DEFAULT '[]',
            time TEXT DEFAULT '',
            adicional REAL DEFAULT 0.0,
            descripcion TEXT DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE manicurists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            profit_percentage REAL DEFAULT 40.0
          )
        ''');
        // Simulates: clients was dropped and clients_new was fully copied,
        // but the application stopped before the final rename.
        await db.execute('''
          CREATE TABLE clients_new (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            phone TEXT NOT NULL DEFAULT '',
            name TEXT NOT NULL,
            last_name TEXT DEFAULT '',
            birth_day INTEGER,
            birth_month INTEGER,
            location TEXT DEFAULT ''
          )
        ''');
        await db.insert('clients_new', {
          'id': 1,
          'phone': '300',
          'name': 'Ana',
          'last_name': 'Perez',
        });
      },
    ),
  );
  await db.close();
}
