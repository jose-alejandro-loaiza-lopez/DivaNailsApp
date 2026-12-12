import 'dart:convert';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Current schema version.
///
/// Version 5 removes the legacy JSON columns and is reached through a full
/// rebuild from v2/v3/v4 databases.
const int kDatabaseVersion = 5;

class DatabaseSchema {
  const DatabaseSchema._();

  static Future<void> create(Database db, int version) async {
    await db.execute(_createServicesTableSql('services'));
    await db.execute(_createAppointmentsTableSql('appointments'));
    await db.execute(_createManicuristsTableSql('manicurists'));
    await db.execute(_createClientsTableSql('clients'));
    await _createNormalizedTables(db);
    await _createIndexes(db);
    await _createIntegrityTriggers(db);
  }

  static Future<void> upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 5) {
      await _migrateToV5(db);
    }
  }

  static Future<void> onOpen(Database db) async {
    // Foreign keys remain OFF because the application enforces referential
    // integrity in code (a legacy decision kept for database compatibility).
    await db.execute('PRAGMA foreign_keys = OFF');
    await db.transaction((txn) async {
      await repairClientsTable(txn);
      await migrateClientsSchema(txn);
    });
  }

  /// Rebuilds appointments into the normalized v5 schema.
  ///
  /// The operation is atomic thanks to sqflite's upgrade transaction. Data is
  /// copied from normalized child tables when available; otherwise it is read
  /// from the legacy JSON columns.
  static Future<void> _migrateToV5(Database db) async {
    final tables = await _tableNames(db);
    if (!tables.contains('appointments')) {
      await db.execute(_createAppointmentsTableSql('appointments'));
      await _createNormalizedTables(db);
      await _createIndexes(db);
      await _createIntegrityTriggers(db);
      return;
    }

    final columns = await _tableColumns(db, 'appointments');
    final jsonColumns =
        columns.contains('service_ids') || columns.contains('payment_data');
    final hasServiceTable = tables.contains('appointment_services');
    final hasPaymentTable = tables.contains('appointment_payments');

    if (!jsonColumns && hasServiceTable && hasPaymentTable) {
      await _createIndexes(db);
      await _createIntegrityTriggers(db);
      return;
    }

    await _createNormalizedTables(db, suffix: '_new');
    await db.execute(_createAppointmentsTableSql('appointments_new'));

    final rows = await db.query('appointments');
    for (final row in rows) {
      final appointmentId = row['id'] as int;
      await db.insert('appointments_new', {
        'id': appointmentId,
        'client_name': _value(row, columns, 'client_name', ''),
        'client_id': _value(row, columns, 'client_id', null),
        'client_phone': _value(row, columns, 'client_phone', ''),
        'manicurist_id': _value(row, columns, 'manicurist_id', null),
        'manicurist_name': _value(row, columns, 'manicurist_name', ''),
        'date': _value(row, columns, 'date', '1970-01-01'),
        'total_price': _value(row, columns, 'total_price', 0.0),
        'time': _value(row, columns, 'time', ''),
        'adicional': _value(row, columns, 'adicional', 0.0),
        'descripcion': _value(row, columns, 'descripcion', ''),
      });

      var services = hasServiceTable
          ? await db.query(
              'appointment_services',
              where: 'appointment_id = ?',
              whereArgs: [appointmentId],
            )
          : <Map<String, Object?>>[];
      var payments = hasPaymentTable
          ? await db.query(
              'appointment_payments',
              where: 'appointment_id = ?',
              whereArgs: [appointmentId],
            )
          : <Map<String, Object?>>[];

      if (services.isEmpty && jsonColumns) {
        services = _decodeLegacyList(row['service_ids']);
      }
      if (payments.isEmpty && jsonColumns) {
        payments = _decodeLegacyList(row['payment_data']);
      }

      for (final service in services) {
        await db.insert('appointment_services_new', {
          'appointment_id': appointmentId,
          'service_id': _asInt(service['service_id']),
          'name': _asText(service['name']),
          'price': _asDouble(service['price']),
        });
      }
      for (final payment in payments) {
        await db.insert('appointment_payments_new', {
          'appointment_id': appointmentId,
          'method': _asText(payment['method']),
          'amount': _asDouble(payment['amount']),
        });
      }
    }

    await db.execute('DROP TABLE IF EXISTS appointment_services');
    await db.execute('DROP TABLE IF EXISTS appointment_payments');
    await db.execute('DROP TABLE IF EXISTS appointments');
    await db.execute('ALTER TABLE appointments_new RENAME TO appointments');
    await db.execute(
      'ALTER TABLE appointment_services_new RENAME TO appointment_services',
    );
    await db.execute(
      'ALTER TABLE appointment_payments_new RENAME TO appointment_payments',
    );

    await _createIndexes(db);
    await _createIntegrityTriggers(db);
  }

  static Future<Set<String>> _tableNames(DatabaseExecutor db) async {
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    return rows.map((row) => row['name'] as String).toSet();
  }

  static Future<Set<String>> _tableColumns(
    DatabaseExecutor db,
    String table,
  ) async {
    final rows = await db.rawQuery('PRAGMA table_info($table)');
    return rows.map((row) => row['name'] as String).toSet();
  }

  static dynamic _value(
    Map<String, Object?> row,
    Set<String> columns,
    String column,
    dynamic fallback,
  ) => columns.contains(column) ? row[column] : fallback;

  static Future<void> _createIndexes(DatabaseExecutor db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_appointments_date ON appointments(date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_appointments_client ON appointments(client_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_appointments_manicurist ON appointments(manicurist_id)',
    );
  }

  static Future<void> _createNormalizedTables(
    DatabaseExecutor db, {
    String suffix = '',
  }) async {
    await db.execute(
      _createServiceEntriesTableSql('appointment_services$suffix'),
    );
    await db.execute(
      _createPaymentEntriesTableSql('appointment_payments$suffix'),
    );
    if (suffix.isEmpty) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_appointment_services_appointment '
        'ON appointment_services(appointment_id)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_appointment_payments_appointment '
        'ON appointment_payments(appointment_id)',
      );
    }
  }

  static Future<void> _createIntegrityTriggers(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_appointment_services_insert_non_negative
      BEFORE INSERT ON appointment_services
      WHEN NEW.price < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointment_services.price must be >= 0');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_appointment_services_update_non_negative
      BEFORE UPDATE ON appointment_services
      WHEN NEW.price < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointment_services.price must be >= 0');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_appointment_payments_insert_non_negative
      BEFORE INSERT ON appointment_payments
      WHEN NEW.amount < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointment_payments.amount must be >= 0');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_appointment_payments_update_non_negative
      BEFORE UPDATE ON appointment_payments
      WHEN NEW.amount < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointment_payments.amount must be >= 0');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_appointments_insert_non_negative_adicional
      BEFORE INSERT ON appointments
      WHEN NEW.adicional < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointments.adicional must be >= 0');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_appointments_update_non_negative_adicional
      BEFORE UPDATE ON appointments
      WHEN NEW.adicional < 0
      BEGIN
        SELECT RAISE(ABORT, 'appointments.adicional must be >= 0');
      END
    ''');
  }

  static Future<void> repairClientsTable(DatabaseExecutor db) async {
    await db.execute('DROP TABLE IF EXISTS clients_old');
    try {
      await db.query('clients', limit: 1);
      return;
    } catch (_) {
      // The table is missing; try to recover a pending migration first.
    }

    try {
      final pending = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'clients_new'",
      );
      if (pending.isNotEmpty) {
        await db.execute('ALTER TABLE clients_new RENAME TO clients');
        return;
      }
    } catch (_) {
      // Fall through and create a fresh table.
    }
    await db.execute(_createClientsTableSql('clients'));
  }

  static Future<void> migrateClientsSchema(DatabaseExecutor db) async {
    List<Map<String, dynamic>> info;
    try {
      info = await db.rawQuery('PRAGMA table_info(clients)');
    } catch (_) {
      return;
    }
    if (info.isEmpty) return;

    final columns = info.map((column) => column['name'] as String).toSet();
    final phoneColumn = info.firstWhere(
      (column) => column['name'] == 'phone',
      orElse: () => <String, dynamic>{'notnull': 0},
    );
    const requiredColumns = {
      'id',
      'phone',
      'name',
      'last_name',
      'birth_day',
      'birth_month',
      'location',
    };
    final missingRequiredColumns = !requiredColumns.every(columns.contains);
    final legacyNotNullPhone =
        phoneColumn['notnull'] == 1 && phoneColumn['dflt_value'] == null;
    if (!missingRequiredColumns && !legacyNotNullPhone) return;

    await db.execute('DROP TABLE IF EXISTS clients_new');
    await db.execute(_createClientsTableSql('clients_new'));

    const targetColumns = [
      'id',
      'phone',
      'name',
      'last_name',
      'birth_day',
      'birth_month',
      'location',
    ];
    final selectExpressions = targetColumns
        .map((column) {
          if (columns.contains(column)) {
            switch (column) {
              case 'phone':
              case 'name':
              case 'last_name':
              case 'location':
                return "COALESCE($column, '')";
              default:
                return column;
            }
          }
          switch (column) {
            case 'phone':
            case 'name':
            case 'last_name':
            case 'location':
              return "''";
            default:
              return 'NULL';
          }
        })
        .join(', ');

    await db.execute(
      'INSERT INTO clients_new (${targetColumns.join(', ')}) '
      'SELECT $selectExpressions FROM clients',
    );
    await db.execute('DROP TABLE clients');
    await db.execute('ALTER TABLE clients_new RENAME TO clients');
  }

  static String _createServicesTableSql(String name) =>
      '''
    CREATE TABLE $name (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      price REAL NOT NULL
    )
  ''';

  static String _createAppointmentsTableSql(String name) =>
      '''
    CREATE TABLE $name (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      client_name TEXT DEFAULT '',
      client_id INTEGER,
      client_phone TEXT DEFAULT '',
      manicurist_id INTEGER,
      manicurist_name TEXT DEFAULT '',
      date TEXT NOT NULL,
      total_price REAL NOT NULL,
      time TEXT DEFAULT '',
      adicional REAL DEFAULT 0.0,
      descripcion TEXT DEFAULT ''
    )
  ''';

  static String _createManicuristsTableSql(String name) =>
      '''
    CREATE TABLE $name (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      profit_percentage REAL DEFAULT 40.0
    )
  ''';

  static String _createServiceEntriesTableSql(String name) =>
      '''
    CREATE TABLE IF NOT EXISTS $name (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      appointment_id INTEGER NOT NULL,
      service_id INTEGER,
      name TEXT DEFAULT '',
      price REAL NOT NULL DEFAULT 0
    )
  ''';

  static String _createPaymentEntriesTableSql(String name) =>
      '''
    CREATE TABLE IF NOT EXISTS $name (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      appointment_id INTEGER NOT NULL,
      method TEXT DEFAULT '',
      amount REAL NOT NULL DEFAULT 0
    )
  ''';

  static String _createClientsTableSql(String tableName) =>
      '''
    CREATE TABLE $tableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      phone TEXT NOT NULL DEFAULT '',
      name TEXT NOT NULL,
      last_name TEXT DEFAULT '',
      birth_day INTEGER,
      birth_month INTEGER,
      location TEXT DEFAULT ''
    )
  ''';

  static List<Map<String, dynamic>> _decodeLegacyList(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((entry) {
        return Map<String, dynamic>.from(entry);
      }).toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.whereType<Map>().map((entry) {
            return Map<String, dynamic>.from(entry);
          }).toList();
        }
      } catch (_) {
        // Ignore malformed legacy JSON; keep the row usable.
      }
    }
    return const [];
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.')) ?? 0;
    }
    return 0;
  }

  static String _asText(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}
