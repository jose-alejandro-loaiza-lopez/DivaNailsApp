import '../../domain/entities/manicurist.dart';
import '../../domain/repositories/manicurist_repository.dart';
import '../database/app_database.dart';

class SqfliteManicuristRepository implements ManicuristRepository {
  const SqfliteManicuristRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<Manicurist>> getAll() async {
    final db = await _database.database;
    final maps = await db.query('manicurists', orderBy: 'id ASC');
    return maps.map(Manicurist.fromMap).toList();
  }

  @override
  Future<int> insert(Manicurist manicurist) async {
    final db = await _database.database;
    return db.insert('manicurists', manicurist.toMap());
  }

  /// Keeps the denormalised manicurist name in appointments in sync.
  @override
  Future<int> update(Manicurist manicurist) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      final id = await txn.update(
        'manicurists',
        manicurist.toMap(),
        where: 'id = ?',
        whereArgs: [manicurist.id],
      );
      await txn.update(
        'appointments',
        {'manicurist_name': manicurist.name},
        where:
            'manicurist_id = ? AND '
            'COALESCE(manicurist_name, \'\') <> ?',
        whereArgs: [manicurist.id, manicurist.name],
      );
      return id;
    });
  }

  /// Deletes the manicurist but preserves the name on historical appointments.
  @override
  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'manicurists',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isNotEmpty) {
        await txn.update(
          'appointments',
          {'manicurist_name': rows.first['name'], 'manicurist_id': null},
          where: 'manicurist_id = ?',
          whereArgs: [id],
        );
      } else {
        await txn.update(
          'appointments',
          {'manicurist_id': null},
          where: 'manicurist_id = ?',
          whereArgs: [id],
        );
      }
      return txn.delete('manicurists', where: 'id = ?', whereArgs: [id]);
    });
  }
}
