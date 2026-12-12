import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../database/app_database.dart';
import '../database/sql_date.dart';

class SqfliteAppointmentRepository implements AppointmentRepository {
  const SqfliteAppointmentRepository(this._database);

  final AppDatabase _database;

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _database.database;
    return db.insert('appointments', appointment.toMap());
  }

  @override
  Future<int> update(Appointment appointment) async {
    final db = await _database.database;
    return db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  @override
  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Appointment>> getByDate(DateTime date) async {
    final db = await _database.database;
    final maps = await db.query(
      'appointments',
      where: 'date = ?',
      whereArgs: [formatSqlDate(date)],
      orderBy: "(time = '' OR time IS NULL) ASC, time ASC, id ASC",
    );
    return maps.map(Appointment.fromMap).toList();
  }

  @override
  Future<List<Appointment>> getInRange(DateTime from, DateTime to) async {
    final db = await _database.database;
    final maps = await db.query(
      'appointments',
      where: 'date >= ? AND date <= ?',
      whereArgs: [formatSqlDate(from), formatSqlDate(to)],
      orderBy: 'date ASC, time ASC, id ASC',
    );
    return maps.map(Appointment.fromMap).toList();
  }

  @override
  Future<List<Appointment>> getByClient(int clientId) async {
    final db = await _database.database;
    final maps = await db.query(
      'appointments',
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'date DESC, time DESC',
    );
    return maps.map(Appointment.fromMap).toList();
  }
}
