import '../../domain/entities/appointment.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/manicurist.dart';
import '../../domain/entities/service.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/manicurist_repository.dart';
import '../../domain/repositories/service_repository.dart';
import '../../domain/services/stats_calculator.dart';

/// Raw data loaded for a reporting period.
class StatsSnapshot {
  const StatsSnapshot({
    required this.appointments,
    required this.manicurists,
    required this.services,
    required this.clients,
  });

  final List<Appointment> appointments;
  final List<Manicurist> manicurists;
  final List<Service> services;
  final List<Client> clients;

  PeriodStats get stats => calculatePeriodStats(
    appointments: appointments,
    manicurists: manicurists,
  );
}

/// Loads report data and delegates the arithmetic to the pure domain
/// calculator. Widgets never perform financial calculations.
class StatsService {
  StatsService(
    this._appointments,
    this._manicurists,
    this._services,
    this._clients,
  );

  final AppointmentRepository _appointments;
  final ManicuristRepository _manicurists;
  final ServiceRepository _services;
  final ClientRepository _clients;

  List<Manicurist>? _manicuristsCache;
  List<Service>? _servicesCache;
  List<Client>? _clientsCache;

  Future<StatsSnapshot> load(
    DateTime from,
    DateTime to, {
    bool refreshCatalogs = false,
  }) async {
    if (refreshCatalogs) invalidateCatalogs();

    final results = await Future.wait<Object>([
      _appointments.getInRange(from, to),
      _loadManicurists(),
      _loadServices(),
      _loadClients(),
    ]);

    return StatsSnapshot(
      appointments: results[0] as List<Appointment>,
      manicurists: results[1] as List<Manicurist>,
      services: results[2] as List<Service>,
      clients: results[3] as List<Client>,
    );
  }

  void invalidateCatalogs() {
    _manicuristsCache = null;
    _servicesCache = null;
    _clientsCache = null;
  }

  Future<List<Manicurist>> _loadManicurists() async {
    final cached = _manicuristsCache;
    if (cached != null) return cached;
    return _manicuristsCache = await _manicurists.getAll();
  }

  Future<List<Service>> _loadServices() async {
    final cached = _servicesCache;
    if (cached != null) return cached;
    return _servicesCache = await _services.getAll();
  }

  Future<List<Client>> _loadClients() async {
    final cached = _clientsCache;
    if (cached != null) return cached;
    return _clientsCache = await _clients.getAll();
  }
}
