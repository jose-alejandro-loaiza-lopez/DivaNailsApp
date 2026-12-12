import 'package:diva_nails/domain/services/date_only.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('removes time and timezone components', () {
    final value = dateOnly(DateTime(2024, 6, 1, 23, 59, 59));

    expect(value, DateTime(2024, 6, 1));
    expect(value.hour, 0);
    expect(value.minute, 0);
  });

  test('compares dates by calendar day', () {
    expect(
      isSameDate(DateTime(2024, 6, 1, 1), DateTime(2024, 6, 1, 23)),
      isTrue,
    );
    expect(isSameDate(DateTime(2024, 6, 1), DateTime(2024, 6, 2)), isFalse);
  });
}
