import 'package:diva_nails/application/services/service_catalog_service.dart';
import 'package:diva_nails/domain/entities/service.dart';
import 'package:diva_nails/domain/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeServiceRepository repository;
  late ServiceCatalogService service;

  setUp(() {
    repository = FakeServiceRepository();
    service = ServiceCatalogService(repository);
  });

  test('creates a service parsing comma decimals', () async {
    await service.create(name: ' Manicure ', priceInput: '25,5');

    expect(repository.services.single.name, 'Manicure');
    expect(repository.services.single.price, 25.5);
  });

  test('rejects invalid service data', () async {
    await expectLater(
      service.create(name: '', priceInput: '10'),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.create(name: 'Manicure', priceInput: '0'),
      throwsA(isA<ValidationException>()),
    );
    expect(repository.services, isEmpty);
  });

  test('updates a service', () async {
    repository.services.add(Service(id: 1, name: 'Old', price: 10));

    await service.update(
      repository.services.single,
      name: 'New',
      priceInput: '15',
    );

    expect(repository.services.single.name, 'New');
    expect(repository.services.single.price, 15);
  });

  test('does not write when the service has no real changes', () async {
    repository.services.add(Service(id: 1, name: 'Manicure', price: 10));
    repository.updateCalls = 0;

    await service.update(
      repository.services.single,
      name: ' Manicure ',
      priceInput: '10,0',
    );

    expect(repository.updateCalls, 0);
  });

  test('loads services sorted by name', () async {
    repository.services.addAll([
      Service(id: 1, name: 'Zeta', price: 1),
      Service(id: 2, name: 'alfa', price: 1),
      Service(id: 3, name: 'Beta', price: 1),
    ]);

    final sorted = await service.loadSorted();

    expect(sorted.map((service) => service.name).toList(), [
      'alfa',
      'Beta',
      'Zeta',
    ]);
  });

  test('deletes a service', () async {
    repository.services.add(Service(id: 1, name: 'Manicure', price: 10));

    await service.delete(1);

    expect(repository.services, isEmpty);
  });
}
