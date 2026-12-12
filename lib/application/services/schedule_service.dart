import '../../domain/entities/appointment.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/manicurist.dart';
import '../../domain/entities/service.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/manicurist_repository.dart';
import '../../domain/repositories/service_repository.dart';
import '../../domain/services/appointment_validator.dart';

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
  ScheduleService(
    this._appointments,
    this._services,
    this._manicurists,
    this._clients,
  );

  final AppointmentRepository _appointments;
  final ServiceRepository _services;
  final ManicuristRepository _manicurists;
  final ClientRepository _clients;

  List<Service>? _servicesCache;
  List<Manicurist>? _manicuristsCache;
  List<Client>? _clientsCache;

  Future<DailySchedule> loadDay(
    DateTime date, {
    bool refreshCatalogs = false,
  }) async {
    if (refreshCatalogs) invalidateCatalogs();

    final results = await Future.wait<Object>([
      _appointments.getByDate(date),
      _loadServices(),
      _loadManicurists(),
      _loadClients(),
      _clients.appointmentCountsByClient(),
    ]);

    return DailySchedule(
      date: date,
      appointments: results[0] as List<Appointment>,
      services: results[1] as List<Service>,
      manicurists: results[2] as List<Manicurist>,
      clients: results[3] as List<Client>,
      appointmentCounts: results[4] as Map<int, int>,
    );
  }

  void invalidateCatalogs() {
    _servicesCache = null;
    _manicuristsCache = null;
    _clientsCache = null;
  }

  Future<List<Service>> _loadServices() async {
    final cached = _servicesCache;
    if (cached != null) return cached;
    return _servicesCache = await _services.getAll();
  }

  Future<List<Manicurist>> _loadManicurists() async {
    final cached = _manicuristsCache;
    if (cached != null) return cached;
    return _manicuristsCache = await _manicurists.getAll();
  }

  Future<List<Client>> _loadClients() async {
    final cached = _clientsCache;
    if (cached != null) return cached;
    return _clientsCache = await _clients.getAll();
  }

  /// Inserts a new appointment or updates an existing one and returns the
  /// persisted entity (with its generated id for new records).
  Future<Appointment> save(Appointment appointment) async {
    validateAppointmentForSave(appointment);
    if (appointment.id == null) {
      final id = await _appointments.insert(appointment);
      return appointment.copyWith(id: id);
    }
    await _appointments.update(appointment);
    return appointment;
  }

  Future<void> delete(int id) => _appointments.delete(id);
}
