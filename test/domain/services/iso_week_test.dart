import 'package:diva_nails/domain/services/iso_week.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('identifies ISO weeks around the year boundary', () {
    expect(isoWeekOf(DateTime(2024, 1, 1)), const IsoWeek(week: 1, year: 2024));
    expect(
      isoWeekOf(DateTime(2023, 1, 1)),
      const IsoWeek(week: 52, year: 2022),
    );
    expect(
      isoWeekOf(DateTime(2020, 12, 31)),
      const IsoWeek(week: 53, year: 2020),
    );
    expect(
      isoWeekOf(DateTime(2021, 1, 1)),
      const IsoWeek(week: 53, year: 2020),
    );
  });

  test('computes the Monday of a given ISO week', () {
    expect(mondayOfIsoWeek(2024, 1), DateTime.utc(2024, 1, 1));
    expect(mondayOfIsoWeek(2023, 52), DateTime.utc(2023, 12, 25));
    expect(mondayOfIsoWeek(2022, 52), DateTime.utc(2022, 12, 26));
    expect(mondayOfIsoWeek(2024, 10), DateTime.utc(2024, 3, 4));
  });

  test('knows how many ISO weeks a year has', () {
    expect(isoWeeksInYear(2020), 53);
    expect(isoWeeksInYear(2021), 52);
    expect(isoWeeksInYear(2023), 52);
    expect(isoWeeksInYear(2024), 52);
  });

  test('round-trips every month of a leap and a regular year', () {
    for (final year in [2023, 2024]) {
      for (var month = 1; month <= 12; month++) {
        final date = DateTime(year, month, 15);
        final week = isoWeekOf(date);
        final monday = mondayOfIsoWeek(week.year, week.week);
        expect(date.difference(monday).inDays, inInclusiveRange(0, 6));
      }
    }
  });
}
