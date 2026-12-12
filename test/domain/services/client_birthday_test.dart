import 'package:diva_nails/domain/entities/client.dart';
import 'package:diva_nails/domain/services/client_birthday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2024, 6, 1);

  test('finds the next birthday later this year or next year', () {
    final upcoming = Client(name: 'Ana', birthDay: 4, birthMonth: 7);
    final passed = Client(name: 'Luis', birthDay: 15, birthMonth: 5);

    expect(nextBirthday(upcoming, today), DateTime(2024, 7, 4));
    expect(nextBirthday(passed, today), DateTime(2025, 5, 15));
    expect(nextBirthday(Client(name: 'Sin fecha'), today), isNull);
  });

  test('detects a birthday today', () {
    final client = Client(name: 'Ana', birthDay: 1, birthMonth: 6);

    expect(isBirthdayToday(client, today), isTrue);
    expect(isBirthdayToday(client, DateTime(2024, 6, 2)), isFalse);
    expect(isBirthdayToday(Client(name: 'Sin fecha'), today), isFalse);
  });

  test('validates real calendar dates', () {
    expect(isValidBirthday(29, 2), isTrue);
    expect(isValidBirthday(30, 2), isFalse);
    expect(isValidBirthday(31, 4), isFalse);
    expect(isValidBirthday(31, 12), isTrue);
    expect(isValidBirthday(null, 12), isFalse);
    expect(isValidBirthday(1, 13), isFalse);
  });

  test('sorts by next birthday and falls back to name', () {
    final clients = [
      Client(name: 'Zoe'),
      Client(name: 'Luis', birthDay: 15, birthMonth: 5),
      Client(name: 'Ana', birthDay: 4, birthMonth: 7),
      Client(name: 'Beto'),
    ];

    final sorted = sortClientsByNextBirthday(clients, today);

    expect(sorted.map((client) => client.name).toList(), [
      'Ana',
      'Luis',
      'Beto',
      'Zoe',
    ]);
  });

  test('filters by name, last name or phone', () {
    final clients = [
      Client(name: 'Ana', lastName: 'Perez', phone: '300 111 2222'),
      Client(name: 'Maria', lastName: 'Gomez', phone: '311 333 4444'),
    ];

    expect(filterClients(clients, 'ana').single.name, 'Ana');
    expect(filterClients(clients, 'gomez').single.name, 'Maria');
    expect(filterClients(clients, '2222').single.name, 'Ana');
    expect(filterClients(clients, '').length, 2);
    expect(filterClients(clients, 'nadie'), isEmpty);
  });
}
