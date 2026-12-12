import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Current schema version. It must stay in sync with released databases.
const int kDatabaseVersion = 2;

/// SQL schema and migrations.
///
/// The table/column layout is intentionally identical to the previous
/// `DatabaseHelper`. Existing databases can be opened in place without any
/// manual export/import.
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
  }

  static Future<void> upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createIndexes(db);
    }
  }

  static Future<void> onOpen(Database db) async {
    // Foreign keys remain OFF because the application enforces referential
    // integrity in code (a legacy decision kept for database compatibility).
    await db.execute('PRAGMA foreign_keys = OFF');
    await repairClientsTable(db);
    await migrateClientsSchema(db);
  }

  static Future<void> _createIndexes(Database db) async {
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

  /// Recreates a missing `clients` table in old/corrupt installations.
  ///
  /// If a previous migration copied the data into `clients_new` but crashed
  /// before renaming it, the copied table is recovered instead of creating an
  /// empty table. This prevents losing the client catalog.
  static Future<void> repairClientsTable(Database db) async {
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
  static Future<void> migrateClientsSchema(Database db) async {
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
}
