import 'package:diva_nails/application/services/schedule_service.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeAppointmentRepository appointments;
  late FakeServiceRepository services;
  late FakeManicuristRepository manicurists;
  late FakeClientRepository clients;
  late ScheduleService service;

  Appointment appointment({int? id, DateTime? date, int? clientId}) =>
      Appointment(
        id: id,
        serviceEntries: const [],
        date: date ?? DateTime(2024, 6, 1),
        totalPrice: 50,
        clientId: clientId,
      );

  setUp(() {
    appointments = FakeAppointmentRepository([appointment(id: 1)]);
    services = FakeServiceRepository([
      Service(id: 1, name: 'Manicure', price: 50),
    ]);
    manicurists = FakeManicuristRepository([Manicurist(id: 1, name: 'Rosa')]);
    clients = FakeClientRepository([Client(id: 1, name: 'Ana')]);
    clients.counts[1] = 3;
    service = ScheduleService(appointments, services, manicurists, clients);
  });

  test('loads all data required by the daily screen', () async {
    final schedule = await service.loadDay(DateTime(2024, 6, 1));

    expect(schedule.date, DateTime(2024, 6, 1));
    expect(schedule.appointments.single.id, 1);
    expect(schedule.services.single.name, 'Manicure');
    expect(schedule.manicurists.single.name, 'Rosa');
    expect(schedule.clients.single.name, 'Ana');
    expect(schedule.appointmentCounts[1], 3);
  });

  test('caches catalogs until they are invalidated', () async {
    await service.loadDay(DateTime(2024, 6, 1));
    await service.loadDay(DateTime(2024, 6, 2));

    expect(services.getAllCalls, 1);
    expect(manicurists.getAllCalls, 1);
    expect(clients.getAllCalls, 1);

    service.invalidateCatalogs();
    await service.loadDay(DateTime(2024, 6, 2));

    expect(services.getAllCalls, 2);
    expect(manicurists.getAllCalls, 2);
    expect(clients.getAllCalls, 2);
  });

  test('inserts new appointments and returns the generated id', () async {
    final saved = await service.save(appointment(date: DateTime(2024, 6, 2)));

    expect(saved.id, 2);
    expect(appointments.appointments.length, 2);
  });

  test('updates existing appointments', () async {
    final updated = appointments.appointments.single.copyWith(totalPrice: 75);

    final saved = await service.save(updated);

    expect(saved.id, 1);
    expect(appointments.appointments.single.totalPrice, 75);
  });

  test('saves negative additional values as discounts', () async {
    final saved = await service.save(
      appointment(date: DateTime(2024, 6, 2)).copyWith(adicional: -5),
    );

    expect(saved.adicional, -5);
    expect(appointments.insertCalls, 1);
  });

  test('rejects invalid appointments before touching the repository', () async {
    await expectLater(
      service.save(
        appointment(
          date: DateTime(2024, 6, 2),
        ).copyWith(payments: [PaymentEntry(method: 'efectivo', amount: -5)]),
      ),
      throwsA(isA<Exception>()),
    );
    expect(appointments.insertCalls, 0);
  });

  test('deletes appointments', () async {
    await service.delete(1);

    expect(appointments.appointments, isEmpty);
  });
}
