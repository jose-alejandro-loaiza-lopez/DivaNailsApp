import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../database/app_database.dart';

class SqfliteClientRepository implements ClientRepository {
  const SqfliteClientRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<Client>> getAll() async {
    final db = await _database.database;
    final maps = await db.query('clients', orderBy: 'name ASC, last_name ASC');
    return maps.map(Client.fromMap).toList();
  }

  @override
  Future<Client?> getByPhone(String phone) async {
    final db = await _database.database;
    final maps = await db.query(
      'clients',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    if (maps.isEmpty) return null;
    return Client.fromMap(maps.first);
  }

  @override
  Future<int> insert(Client client) async {
    final db = await _database.database;
    return db.insert('clients', client.toMap());
  }

  /// Updates the client and refreshes the denormalised client data stored in
  /// its appointments.
  @override
  Future<int> update(Client client) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      final id = await txn.update(
        'clients',
        client.toMap(),
        where: 'id = ?',
        whereArgs: [client.id],
      );
      await txn.update(
        'appointments',
        {'client_name': client.fullName, 'client_phone': client.phone},
        where:
            'client_id = ? AND '
            '(COALESCE(client_name, \'\') <> ? OR '
            'COALESCE(client_phone, \'\') <> ?)',
        whereArgs: [client.id, client.fullName, client.phone],
      );
      return id;
    });
  }

  /// Deletes the client but preserves the historical appointment snapshot.
  @override
  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      final clients = await txn.query(
        'clients',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (clients.isNotEmpty) {
        final name = (clients.first['name'] as String?) ?? '';
        final lastName = (clients.first['last_name'] as String?) ?? '';
        final fullName = lastName.isNotEmpty ? '$name $lastName' : name;
        await txn.update(
          'appointments',
          {
            'client_name': fullName,
            'client_phone': clients.first['phone'],
            'client_id': null,
          },
          where: 'client_id = ?',
          whereArgs: [id],
        );
      } else {
        await txn.update(
          'appointments',
          {'client_id': null},
          where: 'client_id = ?',
          whereArgs: [id],
        );
      }
      return txn.delete('clients', where: 'id = ?', whereArgs: [id]);
    });
  }

  @override
  Future<int> appointmentCount(int clientId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM appointments WHERE client_id = ?',
      [clientId],
    );
    return result.first['cnt'] as int;
  }

  @override
  Future<Map<int, int>> appointmentCountsByClient() async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT client_id, COUNT(*) as cnt FROM appointments '
      'WHERE client_id IS NOT NULL GROUP BY client_id',
    );
    final counts = <int, int>{};
    for (final row in result) {
      counts[row['client_id'] as int] = row['cnt'] as int;
    }
    return counts;
  }
}
