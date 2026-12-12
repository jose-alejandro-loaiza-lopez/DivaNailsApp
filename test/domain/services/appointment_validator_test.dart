import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/services/appointment_validator.dart';
import 'package:diva_nails/domain/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Appointment appointment({
    double additional = 0,
    List<ServiceEntry> services = const [],
    List<PaymentEntry> payments = const [],
    double total = 100,
  }) => Appointment(
    serviceEntries: services,
    date: DateTime(2024, 6, 1),
    totalPrice: total,
    adicional: additional,
    payments: payments,
  );

  test('accepts blank optional values and overpayments', () {
    final value = appointment(
      payments: [PaymentEntry(method: 'efectivo', amount: 150)],
    );

    expect(() => validateAppointmentForSave(value), returnsNormally);
    expect(hasOverpayment(value), isTrue);
  });

  test('rejects negative additional values', () {
    expect(
      () => validateAppointmentForSave(appointment(additional: -1)),
      throwsA(
        isA<ValidationException>().having(
          (error) => error.message,
          'message',
          'El adicional no puede ser negativo',
        ),
      ),
    );
  });

  test('rejects negative payments', () {
    expect(
      () => validateAppointmentForSave(
        appointment(payments: [PaymentEntry(method: 'nequi', amount: -1)]),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('rejects duplicate services', () {
    expect(
      () => validateAppointmentForSave(
        appointment(
          services: [
            ServiceEntry(serviceId: 1, name: 'Manicure', price: 50),
            ServiceEntry(serviceId: 1, name: 'Manicure', price: 50),
          ],
        ),
      ),
      throwsA(
        isA<ValidationException>().having(
          (error) => error.message,
          'message',
          'No se puede repetir el mismo servicio en una cita',
        ),
      ),
    );
  });

  test('does not flag exact payments as overpayment', () {
    final value = appointment(
      payments: [PaymentEntry(method: 'efectivo', amount: 100)],
    );

    expect(hasOverpayment(value), isFalse);
    expect(() => validateAppointmentForSave(value), returnsNormally);
  });
}
