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
  /// historical appointments and normalized child rows in sync.
  @override
  Future<int> update(Service service) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      final currentRows = await txn.query(
        'services',
        where: 'id = ?',
        whereArgs: [service.id],
        limit: 1,
      );
      final current = currentRows.isEmpty
          ? null
          : Service.fromMap(currentRows.first);

      final id = await txn.update(
        'services',
        service.toMap(),
        where: 'id = ?',
        whereArgs: [service.id],
      );

      if (current != null && current.name == service.name) {
        return id;
      }

      await txn.update(
        'appointment_services',
        {'name': service.name},
        where: 'service_id = ?',
        whereArgs: [service.id],
      );

      final rows = await txn.query(
        'appointments',
        columns: ['id', 'service_ids'],
      );
      for (final row in rows) {
        final raw = _decodeEntries(row['service_ids']);
        var changed = false;
        for (final entry in raw) {
          if (entry['service_id'] == service.id) {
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

  List<Map<String, dynamic>> _decodeEntries(dynamic raw) {
    if (raw is! String || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map>().map((entry) {
        return Map<String, dynamic>.from(entry);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.delete('services', where: 'id = ?', whereArgs: [id]);
  }
}
