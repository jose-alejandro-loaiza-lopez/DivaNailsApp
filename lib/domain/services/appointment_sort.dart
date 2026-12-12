import '../entities/appointment.dart';

/// Compares appointments by time. Appointments without a time go last.
int compareAppointmentsByTime(Appointment a, Appointment b) {
  final aTime = a.time.isEmpty ? 'Z' : a.time;
  final bTime = b.time.isEmpty ? 'Z' : b.time;
  final comparison = aTime.compareTo(bTime);
  if (comparison != 0) return comparison;
  return (a.id ?? 0).compareTo(b.id ?? 0);
}

List<Appointment> sortAppointmentsByTime(Iterable<Appointment> appointments) {
  final result = List<Appointment>.from(appointments);
  result.sort(compareAppointmentsByTime);
  return result;
}
