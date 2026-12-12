import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/service.dart';
import 'package:diva_nails/domain/repositories/appointment_repository.dart';
import 'package:diva_nails/domain/repositories/client_repository.dart';
import 'package:diva_nails/domain/repositories/manicurist_repository.dart';
import 'package:diva_nails/domain/repositories/service_repository.dart';

class FakeServiceRepository implements ServiceRepository {
  FakeServiceRepository([Iterable<Service> seed = const []])
    : services = List<Service>.from(seed) {
    _nextId =
        services.fold<int>(
          0,
          (max, service) =>
              service.id != null && service.id! > max ? service.id! : max,
        ) +
        1;
  }

  final List<Service> services;
  int getAllCalls = 0;
  int insertCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  late int _nextId;

  @override
  Future<List<Service>> getAll() async {
    getAllCalls++;
    return List<Service>.from(services);
  }

  @override
  Future<int> insert(Service service) async {
    insertCalls++;
    final id = service.id ?? _nextId++;
    services.add(service.copyWith(id: id));
    return id;
  }

  @override
  Future<int> update(Service service) async {
    updateCalls++;
    final index = services.indexWhere(
      (candidate) => candidate.id == service.id,
    );
    if (index == -1) return 0;
    services[index] = service;
    return 1;
  }

  @override
  Future<int> delete(int id) async {
    deleteCalls++;
    final before = services.length;
    services.removeWhere((service) => service.id == id);
    return before - services.length;
  }
}

class FakeManicuristRepository implements ManicuristRepository {
  FakeManicuristRepository([Iterable<Manicurist> seed = const []])
    : manicurists = List<Manicurist>.from(seed) {
    _nextId =
        manicurists.fold<int>(
          0,
          (max, manicurist) => manicurist.id != null && manicurist.id! > max
              ? manicurist.id!
              : max,
        ) +
        1;
  }

  final List<Manicurist> manicurists;
  int getAllCalls = 0;
  int insertCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  late int _nextId;

  @override
  Future<List<Manicurist>> getAll() async {
    getAllCalls++;
    return List<Manicurist>.from(manicurists);
  }

  @override
  Future<int> insert(Manicurist manicurist) async {
    insertCalls++;
    final id = manicurist.id ?? _nextId++;
    manicurists.add(manicurist.copyWith(id: id));
    return id;
  }

  @override
  Future<int> update(Manicurist manicurist) async {
    updateCalls++;
    final index = manicurists.indexWhere(
      (candidate) => candidate.id == manicurist.id,
    );
    if (index == -1) return 0;
    manicurists[index] = manicurist;
    return 1;
  }

  @override
  Future<int> delete(int id) async {
    deleteCalls++;
    final before = manicurists.length;
    manicurists.removeWhere((manicurist) => manicurist.id == id);
    return before - manicurists.length;
  }
}

class FakeClientRepository implements ClientRepository {
  FakeClientRepository([Iterable<Client> seed = const []])
    : clients = List<Client>.from(seed) {
    _nextId =
        clients.fold<int>(
          0,
          (max, client) =>
              client.id != null && client.id! > max ? client.id! : max,
        ) +
        1;
  }

  final List<Client> clients;
  final Map<int, int> counts = {};
  int getAllCalls = 0;
  int insertCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  late int _nextId;

  @override
  Future<List<Client>> getAll() async {
    getAllCalls++;
    return List<Client>.from(clients);
  }

  @override
  Future<Client?> getByPhone(String phone) async {
    for (final client in clients) {
      if (client.phone == phone) return client;
    }
    return null;
  }

  @override
  Future<int> insert(Client client) async {
    insertCalls++;
    final id = client.id ?? _nextId++;
    clients.add(client.copyWith(id: id));
    return id;
  }

  @override
  Future<int> update(Client client) async {
    updateCalls++;
    final index = clients.indexWhere((candidate) => candidate.id == client.id);
    if (index == -1) return 0;
    clients[index] = client;
    return 1;
  }

  @override
  Future<int> delete(int id) async {
    deleteCalls++;
    final before = clients.length;
    clients.removeWhere((client) => client.id == id);
    counts.remove(id);
    return before - clients.length;
  }

  @override
  Future<int> appointmentCount(int clientId) async => counts[clientId] ?? 0;

  @override
  Future<Map<int, int>> appointmentCountsByClient() async =>
      Map<int, int>.from(counts);
}

class FakeAppointmentRepository implements AppointmentRepository {
  FakeAppointmentRepository([Iterable<Appointment> seed = const []])
    : appointments = List<Appointment>.from(seed) {
    _nextId =
        appointments.fold<int>(
          0,
          (max, appointment) => appointment.id != null && appointment.id! > max
              ? appointment.id!
              : max,
        ) +
        1;
  }

  final List<Appointment> appointments;
  int insertCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  late int _nextId;

  @override
  Future<int> insert(Appointment appointment) async {
    insertCalls++;
    final id = appointment.id ?? _nextId++;
    appointments.add(appointment.copyWith(id: id));
    return id;
  }

  @override
  Future<int> update(Appointment appointment) async {
    updateCalls++;
    final index = appointments.indexWhere(
      (candidate) => candidate.id == appointment.id,
    );
    if (index == -1) return 0;
    appointments[index] = appointment;
    return 1;
  }

  @override
  Future<int> delete(int id) async {
    deleteCalls++;
    final before = appointments.length;
    appointments.removeWhere((appointment) => appointment.id == id);
    return before - appointments.length;
  }

  @override
  Future<List<Appointment>> getByDate(DateTime date) async => appointments
      .where(
        (appointment) =>
            appointment.date.year == date.year &&
            appointment.date.month == date.month &&
            appointment.date.day == date.day,
      )
      .toList();

  @override
  Future<List<Appointment>> getInRange(DateTime from, DateTime to) async {
    final fromDate = DateTime(from.year, from.month, from.day);
    final toDate = DateTime(to.year, to.month, to.day);
    return appointments.where((appointment) {
      final date = DateTime(
        appointment.date.year,
        appointment.date.month,
        appointment.date.day,
      );
      return !date.isBefore(fromDate) && !date.isAfter(toDate);
    }).toList();
  }

  @override
  Future<List<Appointment>> getByClient(int clientId) async => appointments
      .where((appointment) => appointment.clientId == clientId)
      .toList();
}
