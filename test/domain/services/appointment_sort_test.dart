import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/services/appointment_sort.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Appointment appointment({int? id, String time = ''}) => Appointment(
    id: id,
    serviceEntries: const [],
    date: DateTime(2024, 6, 1),
    totalPrice: 0,
    time: time,
  );

  test('sorts by time and puts empty times last', () {
    final sorted = sortAppointmentsByTime([
      appointment(id: 1, time: '10:00'),
      appointment(id: 2),
      appointment(id: 3, time: '09:00'),
      appointment(id: 4, time: '11:30'),
    ]);

    expect(sorted.map((appointment) => appointment.time).toList(), [
      '09:00',
      '10:00',
      '11:30',
      '',
    ]);
  });

  test('uses id as a stable tie breaker', () {
    final sorted = sortAppointmentsByTime([
      appointment(id: 3, time: '09:00'),
      appointment(id: 1, time: '09:00'),
      appointment(id: 2, time: '09:00'),
    ]);

    expect(sorted.map((appointment) => appointment.id).toList(), [1, 2, 3]);
  });
}
