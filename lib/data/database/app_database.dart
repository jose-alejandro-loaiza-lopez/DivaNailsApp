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
