import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_path_resolver.dart';
import 'database_schema.dart';

/// Owns the SQLite connection lifecycle.
///
/// This is the only place where the database is opened. Repositories receive
/// an instance of this class through constructor injection.
class AppDatabase {
  AppDatabase({
    DatabaseFactory? factory,
    DatabasePathResolver? pathResolver,
    this.fileName = 'diva_nails.db',
  }) : _factory = factory ?? databaseFactory,
       _pathResolver = pathResolver ?? const DefaultDatabasePathResolver();

  /// Application-wide instance (composition root uses it by default).
  static final AppDatabase instance = AppDatabase();

  final String fileName;
  final DatabaseFactory _factory;
  final DatabasePathResolver _pathResolver;

  Database? _database;
  Future<Database>? _opening;
  String _currentPath = '';

  /// Full path of the database file currently in use.
  String get currentPath => _currentPath;

  bool get isOpen => _database != null;

  Future<Database> get database async {
    if (_database != null) return _database!;
    if (_opening != null) return _opening!;

    final opening = _init();
    _opening = opening;
    try {
      final db = await opening;
      _database = db;
      return db;
    } finally {
      _opening = null;
    }
  }

  Future<void> initialize() async {
    await database;
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null) {
      await db.close();
    }
  }

  /// Creates a consistent snapshot without copying a database that may be in
  /// the middle of a write. Uses `VACUUM INTO` while the connection is open.
  Future<void> createConsistentCopy(String targetPath) async {
    final db = _database;
    if (db != null) {
      final escaped = targetPath.replaceAll("'", "''");
      await db.execute("VACUUM INTO '$escaped'");
      return;
    }
    final source = File(_currentPath);
    if (await source.exists()) {
      await source.copy(targetPath);
    }
  }

  /// Verifies that [path] is a readable SQLite database with no obvious
  /// corruption.
  Future<void> verifyIntegrity(String path) async {
    final db = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(readOnly: true),
    );
    try {
      final result = await db.rawQuery('PRAGMA integrity_check');
      final status = result.isEmpty ? null : result.first.values.first;
      if (status?.toString().toLowerCase() != 'ok') {
        throw StateError('La copia de seguridad no superó la verificación');
      }
    } finally {
      await db.close();
    }
  }

  Future<Database> _init() async {
    final path = await _pathResolver.resolve(fileName);
    _currentPath = path;
    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: kDatabaseVersion,
        onCreate: DatabaseSchema.create,
        onUpgrade: DatabaseSchema.upgrade,
        onOpen: DatabaseSchema.onOpen,
      ),
    );
  }
}
