import 'package:diva_nails/application/services/client_service.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:diva_nails/domain/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeClientRepository clients;
  late FakeAppointmentRepository appointments;
  late ClientService service;

  setUp(() {
    clients = FakeClientRepository();
    appointments = FakeAppointmentRepository();
    service = ClientService(
      clients,
      appointments,
      clock: () => DateTime(2024, 6, 1),
    );
  });

  test('creates a normalized client', () async {
    final created = await service.create(
      phone: ' 300 111 2222 ',
      name: '  aNA ',
      lastName: 'pEREZ',
      birthDay: 4,
      birthMonth: 7,
      location: ' calle 1 ',
    );

    expect(created.name, 'Ana');
    expect(created.lastName, 'Perez');
    expect(created.phone, '300 111 2222');
    expect(created.location, 'Calle 1');
    expect(clients.clients.single.name, 'Ana');
  });

  test('rejects invalid client data without persisting it', () async {
    await expectLater(
      service.create(phone: '', name: '   '),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.create(phone: 'abc', name: 'Ana'),
      throwsA(isA<ValidationException>()),
    );
    expect(clients.clients, isEmpty);
  });

  test('updates an existing client and keeps its id', () async {
    final created = await service.create(phone: '1', name: 'Ana');
    clients.clients[0] = created.copyWith(id: 7);

    final updated = await service.update(
      clients.clients[0],
      phone: '2',
      name: 'mARIA',
    );

    expect(updated.id, 7);
    expect(clients.clients.single.name, 'Maria');
    expect(clients.clients.single.phone, '2');
  });

  test('does not write when the client has no real changes', () async {
    final created = await service.create(phone: '1', name: 'Ana');
    clients.clients[0] = created.copyWith(id: 7);
    clients.updateCalls = 0;

    final updated = await service.update(
      clients.clients[0],
      phone: '1',
      name: 'ana',
    );

    expect(updated.name, 'Ana');
    expect(clients.updateCalls, 0);
  });

  test('loads clients sorted by next birthday', () async {
    clients.clients.addAll([
      Client(id: 1, name: 'Zoe'),
      Client(id: 2, name: 'Luis', birthDay: 15, birthMonth: 5),
      Client(id: 3, name: 'Ana', birthDay: 4, birthMonth: 7),
    ]);

    final sorted = await service.loadSorted();

    expect(sorted.map((client) => client.name).toList(), [
      'Ana',
      'Luis',
      'Zoe',
    ]);
  });

  test('delegates appointment history to the appointment repository', () async {
    final appointment = Appointment(
      serviceEntries: const [],
      date: DateTime(2024, 6, 1),
      totalPrice: 0,
      clientId: 5,
    );
    appointments.appointments.add(appointment);

    final history = await service.appointmentsFor(5);

    expect(history, [appointment]);
  });
}
