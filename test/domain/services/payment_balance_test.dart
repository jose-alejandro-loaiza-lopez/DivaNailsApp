import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/services/payment_balance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PaymentEntry payment(String method, double amount) =>
      PaymentEntry(method: method, amount: amount);

  test('no mismatch when no payments were registered', () {
    expect(
      hasPaymentMismatch(total: 100, adicional: 0, payments: const []),
      isFalse,
    );
  });

  test('matches the total including the additional charge', () {
    expect(
      hasPaymentMismatch(
        total: 100,
        adicional: 20,
        payments: [payment('nequi', 80), payment('efectivo', 40)],
      ),
      isFalse,
    );
  });

  test('detects differences larger than one cent', () {
    expect(
      hasPaymentMismatch(
        total: 100,
        adicional: 0,
        payments: [payment('nequi', 99.999)],
      ),
      isFalse,
    );
    expect(
      hasPaymentMismatch(
        total: 100,
        adicional: 0,
        payments: [payment('nequi', 90)],
      ),
      isTrue,
    );
  });

  test('appointment exposes total and payment helpers', () {
    final appointment = Appointment(
      serviceEntries: const [],
      date: DateTime(2024, 1, 1),
      totalPrice: 100,
      adicional: 20,
      payments: [payment('nequi', 120)],
    );

    expect(appointment.grandTotal, 120);
    expect(appointment.paymentsTotal, 120);
    expect(appointment.remaining, 0);
    expect(appointment.hasPaymentMismatch, isFalse);
  });

  test('payment methods have Spanish display names', () {
    expect(payment('nequi', 1).displayMethod, 'Nequi');
    expect(PaymentEntry.displayNameFor('bancolombia'), 'Bancolombia');
    expect(PaymentEntry.displayNameFor('otro'), 'otro');
  });
}
