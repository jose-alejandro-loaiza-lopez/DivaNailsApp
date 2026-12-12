import '../entities/appointment.dart';
import 'money.dart';
import 'validators.dart';

/// Business rules applied before persisting an appointment.
///
/// Blank optional values remain valid; only inconsistent or dangerous values
/// are rejected.
void validateAppointmentForSave(Appointment appointment) {
  if (appointment.adicional < 0) {
    throw const ValidationException('El adicional no puede ser negativo');
  }

  for (final payment in appointment.payments) {
    if (payment.amount < 0) {
      throw const ValidationException('Los pagos no pueden ser negativos');
    }
  }

  final serviceIds = appointment.serviceIds;
  if (serviceIds.toSet().length != serviceIds.length) {
    throw const ValidationException(
      'No se puede repetir el mismo servicio en una cita',
    );
  }
}

/// True when the registered payments exceed the appointment total.
bool hasOverpayment(Appointment appointment) =>
    appointment.payments.isNotEmpty &&
    (appointment.paymentsTotalMoney - appointment.grandTotalMoney) >
        const Money.fromCents(1);
