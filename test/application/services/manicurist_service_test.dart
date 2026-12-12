import 'package:diva_nails/application/services/manicurist_service.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeManicuristRepository repository;
  late ManicuristService service;

  setUp(() {
    repository = FakeManicuristRepository();
    service = ManicuristService(repository);
  });

  test('creates a manicurist with default profitability', () async {
    await service.save(name: ' Rosa ', profitInput: '');

    expect(repository.manicurists.single.name, 'Rosa');
    expect(repository.manicurists.single.profitPercentage, 40);
  });

  test('updates an existing manicurist', () async {
    repository.manicurists.add(
      Manicurist(id: 1, name: 'Rosa', profitPercentage: 40),
    );

    await service.save(
      current: repository.manicurists.single,
      name: 'Rosa M.',
      profitInput: '55,5',
    );

    expect(repository.manicurists.single.name, 'Rosa M.');
    expect(repository.manicurists.single.profitPercentage, 55.5);
  });

  test('does not write when the manicurist has no real changes', () async {
    repository.manicurists.add(
      Manicurist(id: 1, name: 'Rosa', profitPercentage: 40),
    );
    repository.updateCalls = 0;

    await service.save(
      current: repository.manicurists.single,
      name: ' Rosa ',
      profitInput: '40,0',
    );

    expect(repository.updateCalls, 0);
  });

  test('rejects invalid values', () async {
    await expectLater(
      service.save(name: '', profitInput: '40'),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.save(name: 'Rosa', profitInput: 'x'),
      throwsA(isA<ValidationException>()),
    );
    expect(repository.manicurists, isEmpty);
  });
}
