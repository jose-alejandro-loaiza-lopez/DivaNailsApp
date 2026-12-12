import '../entities/service.dart';

abstract interface class ServiceRepository {
  Future<List<Service>> getAll();

  Future<int> insert(Service service);

  Future<int> update(Service service);

  Future<int> delete(int id);
}
