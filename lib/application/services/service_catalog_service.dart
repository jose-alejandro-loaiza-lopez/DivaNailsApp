import '../../domain/entities/service.dart';
import '../../domain/repositories/service_repository.dart';
import '../../domain/services/validators.dart';

/// Application service for the service catalog.
class ServiceCatalogService {
  const ServiceCatalogService(this._repository);

  final ServiceRepository _repository;

  Future<List<Service>> loadSorted() async {
    final services = await _repository.getAll();
    services.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return services;
  }

  Future<void> create({
    required String name,
    required String priceInput,
  }) async {
    final service = Service(
      name: InputValidators.requireServiceName(name),
      price: InputValidators.requireServicePrice(priceInput),
    );
    await _repository.insert(service);
  }

  Future<void> update(
    Service current, {
    required String name,
    required String priceInput,
  }) async {
    final updated = current.copyWith(
      name: InputValidators.requireServiceName(name),
      price: InputValidators.requireServicePrice(priceInput),
    );
    if (updated == current) return;
    await _repository.update(updated);
  }

  Future<void> delete(int id) => _repository.delete(id);
}
