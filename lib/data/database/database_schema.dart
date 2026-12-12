import 'dart:convert';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Current schema version. It must stay in sync with released databases.
const int kDatabaseVersion = 4;

/// SQL schema and migrations.
///
/// The base tables keep the exact layout used by previous releases. Version 3
/// adds normalized child tables for appointment services and payments while
/// preserving the legacy JSON columns.
class DatabaseSchema {
  const DatabaseSchema._();

  static Future<void> create(Database db, int version) async {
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
    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone TEXT NOT NULL DEFAULT '',
        name TEXT NOT NULL,
        last_name TEXT DEFAULT '',
        birth_day INTEGER,
        birth_month INTEGER,
        location TEXT DEFAULT ''
      )
    ''');
    await _createIndexes(db);
    await _createNormalizedTables(db);
    await _createIntegrityTriggers(db);
  }

  static Future<void> upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createIndexes(db);
    }
    if (oldVersion < 3) {
      await _createNormalizedTables(db);
      await _backfillNormalizedAppointments(db);
    }
    if (oldVersion < 4) {
      await _createIntegrityTriggers(db);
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

  static Future<void> _createNormalizedTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS appointment_services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        appointment_id INTEGER NOT NULL,
        service_id INTEGER,
        name TEXT DEFAULT '',
        price REAL NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS appointment_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        appointment_id INTEGER NOT NULL,
        method TEXT DEFAULT '',
        amount REAL NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_appointment_services_appointment '
      'ON appointment_services(appointment_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_appointment_payments_appointment '
      'ON appointment_payments(appointment_id)',
    );
  }

  /// Copies the legacy JSON columns into the normalized child tables.
  ///
  /// Malformed JSON is ignored; the legacy columns remain as the source of
  /// truth fallback for older or partially written rows.
  static Future<void> _backfillNormalizedAppointments(
    DatabaseExecutor db,
  ) async {
    final serviceCountRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM appointment_services',
    );
    final paymentCountRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM appointment_payments',
    );
    final backfillServices = (serviceCountRow.first['cnt'] as int) == 0;
    final backfillPayments = (paymentCountRow.first['cnt'] as int) == 0;
    if (!backfillServices && !backfillPayments) return;

    final rows = await db.query(
      'appointments',
      columns: ['id', 'service_ids', 'payment_data'],
    );
    for (final row in rows) {
      final appointmentId = _asInt(row['id']);
      if (appointmentId == 0) continue;

      if (backfillServices) {
        for (final entry in _decodeLegacyList(row['service_ids'])) {
          await db.insert('appointment_services', {
            'appointment_id': appointmentId,
            'service_id': _asInt(entry['service_id']),
            'name': _asText(entry['name']),
            'price': _asDouble(entry['price']),
          });
        }
      }

      if (backfillPayments) {
        for (final entry in _decodeLegacyList(row['payment_data'])) {
          await db.insert('appointment_payments', {
            'appointment_id': appointmentId,
            'method': _asText(entry['method']),
            'amount': _asDouble(entry['amount']),
          });
        }
      }
    }
  }

  /// Applies database-level guards for values that must never be negative.
  ///
  /// Existing historical rows are not modified; only new writes are blocked.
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

  /// Recreates a missing `clients` table in old/corrupt installations.
  ///
  /// If a previous migration copied the data into `clients_new` but crashed
  /// before renaming it, the copied table is recovered instead of creating an
  /// empty table. This prevents losing the client catalog.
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

  /// Migrates legacy `clients` tables to the current schema.
  ///
  /// Some historical builds created `phone` as NOT NULL or did not have the
  /// `last_name` column. The copy uses explicit columns so both layouts are
  /// accepted and no data is lost.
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
    // A NOT NULL phone without a default comes from an old schema. The
    // current schema also uses NOT NULL, but defines a default, so it is not
    // rebuilt on every application start.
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
