import 'dart:convert';

import '../../domain/entities/service.dart';
import '../../domain/repositories/service_repository.dart';
import '../database/app_database.dart';

class SqfliteServiceRepository implements ServiceRepository {
  const SqfliteServiceRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<Service>> getAll() async {
    final db = await _database.database;
    final maps = await db.query('services', orderBy: 'id ASC');
    return maps.map(Service.fromMap).toList();
  }

  @override
  Future<int> insert(Service service) async {
    final db = await _database.database;
    return db.insert('services', service.toMap());
  }

  /// Updates the service and keeps the denormalised service names stored in
  /// historical appointments in sync (same behaviour as the legacy helper).
  @override
  Future<int> update(Service service) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      final id = await txn.update(
        'services',
        service.toMap(),
        where: 'id = ?',
        whereArgs: [service.id],
      );
      final rows = await txn.query(
        'appointments',
        columns: ['id', 'service_ids'],
      );
      for (final row in rows) {
        final raw = jsonDecode(row['service_ids'] as String) as List<dynamic>;
        var changed = false;
        for (final entry in raw) {
          if (entry is Map<String, dynamic> &&
              entry['service_id'] == service.id) {
            entry['name'] = service.name;
            changed = true;
          }
        }
        if (changed) {
          await txn.update(
            'appointments',
            {'service_ids': jsonEncode(raw)},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      }
      return id;
    });
  }

  @override
  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.delete('services', where: 'id = ?', whereArgs: [id]);
  }
}
