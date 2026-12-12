import '../entities/appointment.dart';

/// Contract for appointment persistence.
///
/// The presentation layer never depends on SQLite directly: it talks to
/// application services, which in turn depend on this abstraction.
abstract interface class AppointmentRepository {
  Future<int> insert(Appointment appointment);

  Future<int> update(Appointment appointment);

  Future<int> delete(int id);

  Future<List<Appointment>> getByDate(DateTime date);

  Future<List<Appointment>> getInRange(DateTime from, DateTime to);

  Future<List<Appointment>> getByClient(int clientId);
}
