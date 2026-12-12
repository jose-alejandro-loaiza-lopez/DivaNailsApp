/// ISO-8601 week helpers used by the cash reports.
class IsoWeek {
  const IsoWeek({required this.week, required this.year});

  final int week;
  final int year;

  @override
  bool operator ==(Object other) =>
      other is IsoWeek && other.week == week && other.year == year;

  @override
  int get hashCode => Object.hash(week, year);

  @override
  String toString() => 'IsoWeek($year, $week)';
}

/// Returns the ISO week and ISO week-year that contain [date].
IsoWeek isoWeekOf(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final dayOfYear = day.difference(DateTime.utc(day.year, 1, 1)).inDays + 1;
  var week = (dayOfYear - day.weekday + 10) ~/ 7;

  if (week < 1) {
    return isoWeekOf(DateTime.utc(day.year - 1, 12, 31));
  }
  if (week > isoWeeksInYear(day.year)) {
    return IsoWeek(week: 1, year: day.year + 1);
  }
  return IsoWeek(week: week, year: day.year);
}

/// Monday (UTC) of the given ISO week.
DateTime mondayOfIsoWeek(int year, int week) {
  final januaryFourth = DateTime.utc(year, 1, 4);
  final firstMonday = januaryFourth.subtract(
    Duration(days: januaryFourth.weekday - 1),
  );
  return firstMonday.add(Duration(days: (week - 1) * 7));
}

/// Number of ISO weeks in [year] (52 or 53).
int isoWeeksInYear(int year) {
  final januaryFirstWeekday = DateTime.utc(year, 1, 1).weekday;
  final isLeapYear = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
  final startsOnThursday = januaryFirstWeekday == DateTime.thursday;
  final leapStartingOnWednesday =
      isLeapYear && januaryFirstWeekday == DateTime.wednesday;
  return startsOnThursday || leapStartingOnWednesday ? 53 : 52;
}
