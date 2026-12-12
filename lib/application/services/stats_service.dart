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
  const StatsService(
    this._appointments,
    this._manicurists,
    this._services,
    this._clients,
  );

  final AppointmentRepository _appointments;
  final ManicuristRepository _manicurists;
  final ServiceRepository _services;
  final ClientRepository _clients;

  Future<StatsSnapshot> load(DateTime from, DateTime to) async {
    final appointments = await _appointments.getInRange(from, to);
    final manicurists = await _manicurists.getAll();
    final services = await _services.getAll();
    final clients = await _clients.getAll();
    return StatsSnapshot(
      appointments: appointments,
      manicurists: manicurists,
      services: services,
      clients: clients,
    );
  }
}
