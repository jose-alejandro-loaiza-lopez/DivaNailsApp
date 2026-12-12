import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromMap tolerates missing, null and malformed legacy fields', () {
    final appointment = Appointment.fromMap({
      'id': '7',
      'client_name': null,
      'client_id': '3',
      'service_ids': 'no es json',
      'manicurist_id': null,
      'date': 'fecha-invalida',
      'total_price': null,
      'payment_data': null,
      'adicional': '2,5',
    });

    expect(appointment.id, 7);
    expect(appointment.clientName, '');
    expect(appointment.clientId, 3);
    expect(appointment.serviceEntries, isEmpty);
    expect(appointment.payments, isEmpty);
    expect(appointment.date, DateTime(1970, 1, 1));
    expect(appointment.totalPrice, 0);
    expect(appointment.adicional, 2.5);
    expect(appointment.time, '');
    expect(appointment.descripcion, '');
  });

  test('fromMap ignores invalid entries but keeps valid ones', () {
    final appointment = Appointment.fromMap({
      'id': 1,
      'service_ids':
          '[{"service_id":"2","name":"Manicure","price":"50"}, null, "x"]',
      'payment_data':
          '[{"method":"nequi","amount":"25"}, {"method":null,"amount":null}]',
      'date': '2024-06-01',
      'total_price': 50,
      'client_name': 'Ana',
    });

    expect(appointment.serviceEntries.single.serviceId, 2);
    expect(appointment.serviceEntries.single.price, 50);
    expect(appointment.payments.length, 2);
    expect(appointment.payments.first.method, 'nequi');
    expect(appointment.payments.first.amount, 25);
    expect(appointment.payments.last.method, '');
  });

  test('copyWith can explicitly clear client and manicurist ids', () {
    final original = Appointment(
      id: 1,
      clientId: 10,
      manicuristId: 20,
      serviceEntries: const [],
      date: DateTime(2024, 6, 1),
      totalPrice: 0,
    );

    final cleared = original.copyWith(
      clearClientId: true,
      clearManicuristId: true,
    );

    expect(cleared.clientId, isNull);
    expect(cleared.manicuristId, isNull);
  });

  test('entity equality supports skipping unchanged saves', () {
    final first = Appointment(
      id: 1,
      clientName: 'Ana',
      serviceEntries: [ServiceEntry(serviceId: 1, name: 'Manicure', price: 20)],
      date: DateTime(2024, 6, 1),
      totalPrice: 20,
      payments: [PaymentEntry(method: 'nequi', amount: 20)],
      time: '09:00',
      descripcion: 'Demo',
    );
    final second = Appointment(
      id: 1,
      clientName: 'Ana',
      serviceEntries: [ServiceEntry(serviceId: 1, name: 'Manicure', price: 20)],
      date: DateTime(2024, 6, 1, 15),
      totalPrice: 20,
      payments: [PaymentEntry(method: 'nequi', amount: 20)],
      time: '09:00',
      descripcion: 'Demo',
    );

    expect(first, second);
    expect(first.hashCode, second.hashCode);
  });
}
