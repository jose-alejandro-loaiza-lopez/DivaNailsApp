import '../entities/client.dart';

abstract interface class ClientRepository {
  Future<List<Client>> getAll();

  Future<Client?> getByPhone(String phone);

  Future<int> insert(Client client);

  Future<int> update(Client client);

  Future<int> delete(int id);

  Future<int> appointmentCount(int clientId);

  Future<Map<int, int>> appointmentCountsByClient();
}
