import '../entities/fixed_expense.dart';
import 'date_only.dart';

/// Pure calendar rules for recurring fixed expenses.
///
/// Occurrences are calculated on demand. Future rows are never stored in the
/// database, which keeps the schedule flexible when a definition changes.
class RecurringExpenseSchedule {
  const RecurringExpenseSchedule();

  Iterable<DateTime> occurrences(
    FixedExpense expense,
    DateTime from,
    DateTime to,
  ) sync* {
    if (!expense.active) return;
    final rangeStart = dateOnly(from);
    final rangeEnd = dateOnly(to);
    if (rangeEnd.isBefore(rangeStart)) return;

    final start = dateOnly(expense.startDate);
    final end = expense.endDate == null ? null : dateOnly(expense.endDate!);
    final searchStart = rangeStart.isBefore(start) ? start : rangeStart;
    if (searchStart.isAfter(rangeEnd)) return;

    switch (expense.frequency) {
      case ExpenseFrequency.weekly:
        yield* _weekly(expense, searchStart, rangeEnd, end);
      case ExpenseFrequency.biweekly:
        yield* _monthlyDays(expense, searchStart, rangeEnd, end, [
          expense.firstPayDay,
          expense.secondPayDay,
        ]);
      case ExpenseFrequency.monthly:
        yield* _monthlyDays(expense, searchStart, rangeEnd, end, [
          expense.monthlyDay,
        ]);
    }
  }

  DateTime? nextOccurrence(FixedExpense expense, DateTime after) {
    if (!expense.active) return null;
    final start = dateOnly(after).add(const Duration(days: 1));
    final limit = DateTime(start.year + 2, start.month, start.day);
    for (final occurrence in occurrences(expense, start, limit)) {
      return occurrence;
    }
    return null;
  }

  Iterable<DateTime> _weekly(
    FixedExpense expense,
    DateTime from,
    DateTime to,
    DateTime? end,
  ) sync* {
    final targetWeekday = expense.weeklyDay ?? 1;
    final offset = (targetWeekday - from.weekday + 7) % 7;
    var current = from.add(Duration(days: offset));
    while (!current.isAfter(to)) {
      final allowedByEnd = end == null || !current.isAfter(end);
      if (allowedByEnd) yield current;
      current = current.add(const Duration(days: 7));
    }
  }

  Iterable<DateTime> _monthlyDays(
    FixedExpense expense,
    DateTime from,
    DateTime to,
    DateTime? end,
    List<int?> days,
  ) sync* {
    final validDays = days.whereType<int>().where((day) => day >= 1).toSet();
    if (validDays.isEmpty) return;

    var monthCursor = DateTime(from.year, from.month);
    final lastMonth = DateTime(to.year, to.month);
    while (!monthCursor.isAfter(lastMonth)) {
      final daysInMonth = DateTime(
        monthCursor.year,
        monthCursor.month + 1,
        0,
      ).day;
      final monthDates = <DateTime>{};
      for (final day in validDays) {
        final clamped = day > daysInMonth ? daysInMonth : day;
        monthDates.add(DateTime(monthCursor.year, monthCursor.month, clamped));
      }
      final sorted = monthDates.toList()..sort();
      for (final date in sorted) {
        if (date.isBefore(from) || date.isAfter(to)) continue;
        if (end != null && date.isAfter(end)) continue;
        yield date;
      }
      monthCursor = DateTime(monthCursor.year, monthCursor.month + 1);
    }
  }
}
