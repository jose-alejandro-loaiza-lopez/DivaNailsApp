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

  /// Updates the service and keeps the denormalised service name stored in
  /// historical appointment details in sync.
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
      return id;
    });
  }

  @override
  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.delete('services', where: 'id = ?', whereArgs: [id]);
  }
}
