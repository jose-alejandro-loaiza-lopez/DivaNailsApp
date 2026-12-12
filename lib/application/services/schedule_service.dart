import '../../domain/entities/appointment.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/manicurist.dart';
import '../../domain/entities/service.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/manicurist_repository.dart';
import '../../domain/repositories/service_repository.dart';

/// Everything the daily appointment screen needs in a single read model.
class DailySchedule {
  const DailySchedule({
    required this.date,
    required this.appointments,
    required this.services,
    required this.manicurists,
    required this.clients,
    required this.appointmentCounts,
  });

  final DateTime date;
  final List<Appointment> appointments;
  final List<Service> services;
  final List<Manicurist> manicurists;
  final List<Client> clients;
  final Map<int, int> appointmentCounts;
}

/// Coordinates the repositories for the appointment screen.
class ScheduleService {
  const ScheduleService(
    this._appointments,
    this._services,
    this._manicurists,
    this._clients,
  );

  final AppointmentRepository _appointments;
  final ServiceRepository _services;
  final ManicuristRepository _manicurists;
  final ClientRepository _clients;

  Future<DailySchedule> loadDay(DateTime date) async {
    final appointments = await _appointments.getByDate(date);
    final services = await _services.getAll();
    final manicurists = await _manicurists.getAll();
    final clients = await _clients.getAll();
    final counts = await _clients.appointmentCountsByClient();
    return DailySchedule(
      date: date,
      appointments: appointments,
      services: services,
      manicurists: manicurists,
      clients: clients,
      appointmentCounts: counts,
    );
  }

  /// Inserts a new appointment or updates an existing one and returns the
  /// persisted entity (with its generated id for new records).
  Future<Appointment> save(Appointment appointment) async {
    if (appointment.id == null) {
      final id = await _appointments.insert(appointment);
      return appointment.copyWith(id: id);
    }
    await _appointments.update(appointment);
    return appointment;
  }

  Future<void> delete(int id) => _appointments.delete(id);
}
