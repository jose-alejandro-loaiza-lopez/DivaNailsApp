import '../../domain/entities/appointment.dart';
import '../../domain/entities/client.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/services/client_birthday.dart';
import '../../domain/services/text_normalizer.dart';
import '../../domain/services/validators.dart';

/// Application service for the client catalog.
///
/// Keeps validation and normalisation out of the widgets.
class ClientService {
  ClientService(
    this._repository,
    this._appointmentRepository, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ClientRepository _repository;
  final AppointmentRepository _appointmentRepository;
  final DateTime Function() _clock;

  Future<List<Client>> loadSorted() async {
    final clients = await _repository.getAll();
    return sortClientsByNextBirthday(clients, _clock());
  }

  Future<Map<int, int>> appointmentCounts() =>
      _repository.appointmentCountsByClient();

  Future<List<Appointment>> appointmentsFor(int clientId) =>
      _appointmentRepository.getByClient(clientId);

  Future<Client> create({
    required String phone,
    required String name,
    String lastName = '',
    int? birthDay,
    int? birthMonth,
    String location = '',
  }) async {
    final client = _normalize(
      phone: phone,
      name: name,
      lastName: lastName,
      birthDay: birthDay,
      birthMonth: birthMonth,
      location: location,
    );
    await _repository.insert(client);
    return client;
  }

  Future<Client> update(
    Client current, {
    required String phone,
    required String name,
    String lastName = '',
    int? birthDay,
    int? birthMonth,
    String location = '',
  }) async {
    final client = _normalize(
      id: current.id,
      phone: phone,
      name: name,
      lastName: lastName,
      birthDay: birthDay,
      birthMonth: birthMonth,
      location: location,
    );
    if (client == current) return current;
    await _repository.update(client);
    return client;
  }

  Future<void> delete(int id) => _repository.delete(id);

  Client _normalize({
    int? id,
    required String phone,
    required String name,
    required String lastName,
    required int? birthDay,
    required int? birthMonth,
    required String location,
  }) {
    final normalizedName = capitalizeWords(
      InputValidators.requireClientName(name),
    );
    final normalizedPhone = phone.trim();
    InputValidators.validatePhone(normalizedPhone);
    return Client(
      id: id,
      phone: normalizedPhone,
      name: normalizedName,
      lastName: capitalizeWords(lastName.trim()),
      birthDay: birthDay,
      birthMonth: birthMonth,
      location: capitalizeWords(location.trim()),
    );
  }
}
