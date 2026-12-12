import 'package:diva_nails/domain/entities/client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('birthday fields survive the SQLite map round-trip', () {
    final client = Client(id: 1, name: 'Ana', birthDay: 25, birthMonth: 6);

    final map = client.toMap();
    final restored = Client.fromMap(map);

    expect(map['birth_day'], 25);
    expect(map['birth_month'], 6);
    expect(restored.birthDay, 25);
    expect(restored.birthMonth, 6);
  });

  test('birthDisplay does not swap day and month', () {
    final client = Client(name: 'Ana', birthDay: 25, birthMonth: 6);

    expect(client.birthDisplay, '25 Jun');
  });
}
