import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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
    return db.transaction((txn) async {
      final id = await txn.insert('appointments', appointment.toMap());
      await _replaceDetails(txn, id, appointment);
      return id;
    });
  }

  @override
  Future<int> update(Appointment appointment) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      final updated = await txn.update(
        'appointments',
        appointment.toMap(),
        where: 'id = ?',
        whereArgs: [appointment.id],
      );
      final id = appointment.id;
      if (updated == 0 || id == null) return updated;
      await _replaceDetails(txn, id, appointment);
      return updated;
    });
  }

  @override
  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.transaction((txn) async {
      await txn.delete(
        'appointment_services',
        where: 'appointment_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'appointment_payments',
        where: 'appointment_id = ?',
        whereArgs: [id],
      );
      return txn.delete('appointments', where: 'id = ?', whereArgs: [id]);
    });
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
    return _load(db, maps);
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
    return _load(db, maps);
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
    return _load(db, maps);
  }

  Future<void> _replaceDetails(
    DatabaseExecutor txn,
    int appointmentId,
    Appointment appointment,
  ) async {
    await txn.delete(
      'appointment_services',
      where: 'appointment_id = ?',
      whereArgs: [appointmentId],
    );
    await txn.delete(
      'appointment_payments',
      where: 'appointment_id = ?',
      whereArgs: [appointmentId],
    );

    for (final entry in appointment.serviceEntries) {
      await txn.insert('appointment_services', {
        'appointment_id': appointmentId,
        'service_id': entry.serviceId,
        'name': entry.name,
        'price': entry.price,
      });
    }
    for (final payment in appointment.payments) {
      await txn.insert('appointment_payments', {
        'appointment_id': appointmentId,
        'method': payment.method,
        'amount': payment.amount,
      });
    }
  }

  Future<List<Appointment>> _load(
    DatabaseExecutor db,
    List<Map<String, Object?>> maps,
  ) async {
    if (maps.isEmpty) return const [];
    final ids = maps.map((row) => row['id'] as int).toList();
    final services = await _loadServices(db, ids);
    final payments = await _loadPayments(db, ids);

    return maps.map((row) {
      final id = row['id'] as int;
      final base = Appointment.fromMap(Map<String, dynamic>.from(row));
      return base.copyWith(
        serviceEntries: services[id] ?? base.serviceEntries,
        payments: payments[id] ?? base.payments,
      );
    }).toList();
  }

  Future<Map<int, List<ServiceEntry>>> _loadServices(
    DatabaseExecutor db,
    List<int> ids,
  ) async {
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await db.query(
      'appointment_services',
      where: 'appointment_id IN ($placeholders)',
      whereArgs: ids,
      orderBy: 'id ASC',
    );
    final result = <int, List<ServiceEntry>>{};
    for (final row in rows) {
      final appointmentId = row['appointment_id'] as int;
      result
          .putIfAbsent(appointmentId, () => <ServiceEntry>[])
          .add(ServiceEntry.fromMap(Map<String, dynamic>.from(row)));
    }
    return result;
  }

  Future<Map<int, List<PaymentEntry>>> _loadPayments(
    DatabaseExecutor db,
    List<int> ids,
  ) async {
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await db.query(
      'appointment_payments',
      where: 'appointment_id IN ($placeholders)',
      whereArgs: ids,
      orderBy: 'id ASC',
    );
    final result = <int, List<PaymentEntry>>{};
    for (final row in rows) {
      final appointmentId = row['appointment_id'] as int;
      result
          .putIfAbsent(appointmentId, () => <PaymentEntry>[])
          .add(PaymentEntry.fromMap(Map<String, dynamic>.from(row)));
    }
    return result;
  }
}
