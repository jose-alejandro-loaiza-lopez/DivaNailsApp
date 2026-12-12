import '../entities/client.dart';

/// Returns the next occurrence of [client]'s birthday starting at [from].
///
/// `null` is returned when the client has no birthday configured.
DateTime? nextBirthday(Client client, DateTime from) {
  if (client.birthDay == null || client.birthMonth == null) return null;
  final month = client.birthMonth!;
  final day = client.birthDay!;
  final candidate = DateTime(from.year, month, day);
  if (candidate.isBefore(from)) {
    return DateTime(from.year + 1, month, day);
  }
  return candidate;
}

bool isBirthdayToday(Client client, DateTime today) {
  if (client.birthDay == null || client.birthMonth == null) return false;
  return today.day == client.birthDay && today.month == client.birthMonth;
}

/// Whether the day/month pair exists in the calendar. February 29 is accepted
/// because it is a valid birthday even though it is not present every year.
bool isValidBirthday(int? day, int? month) {
  if (day == null || month == null) return false;
  if (month < 1 || month > 12 || day < 1) return false;
  final maxDay = DateTime(2000, month + 1, 0).day;
  return day <= maxDay;
}

int compareClientsByNextBirthday(Client a, Client b, DateTime today) {
  final aNext = nextBirthday(a, today);
  final bNext = nextBirthday(b, today);
  if (aNext == null && bNext == null) {
    return a.fullName.compareTo(b.fullName);
  }
  if (aNext == null) return 1;
  if (bNext == null) return -1;
  final comparison = aNext.compareTo(bNext);
  if (comparison != 0) return comparison;
  return a.fullName.compareTo(b.fullName);
}

List<Client> sortClientsByNextBirthday(
  Iterable<Client> clients,
  DateTime today,
) {
  final result = List<Client>.from(clients);
  result.sort((a, b) => compareClientsByNextBirthday(a, b, today));
  return result;
}

List<Client> filterClients(Iterable<Client> clients, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return List<Client>.from(clients);
  return clients
      .where(
        (client) =>
            client.phone.toLowerCase().contains(normalized) ||
            client.name.toLowerCase().contains(normalized) ||
            client.lastName.toLowerCase().contains(normalized),
      )
      .toList();
}
