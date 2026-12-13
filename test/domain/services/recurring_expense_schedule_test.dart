import 'package:diva_nails/domain/entities/fixed_expense.dart';
import 'package:diva_nails/domain/services/recurring_expense_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const schedule = RecurringExpenseSchedule();

  FixedExpense expense({
    ExpenseFrequency frequency = ExpenseFrequency.monthly,
    int? weeklyDay,
    int? firstPayDay,
    int? secondPayDay,
    int? monthlyDay,
    DateTime? start,
    DateTime? end,
    bool active = true,
  }) {
    return FixedExpense(
      name: 'Test',
      amountCents: 10000,
      frequency: frequency,
      weeklyDay: weeklyDay,
      firstPayDay: firstPayDay,
      secondPayDay: secondPayDay,
      monthlyDay: monthlyDay,
      startDate: start ?? DateTime(2024, 1, 1),
      endDate: end,
      active: active,
    );
  }

  test('weekly occurrences follow the configured weekday', () {
    final dates = schedule
        .occurrences(
          expense(
            frequency: ExpenseFrequency.weekly,
            weeklyDay: DateTime.wednesday,
          ),
          DateTime(2024, 1, 1),
          DateTime(2024, 1, 31),
        )
        .toList();

    expect(dates, [
      DateTime(2024, 1, 3),
      DateTime(2024, 1, 10),
      DateTime(2024, 1, 17),
      DateTime(2024, 1, 24),
      DateTime(2024, 1, 31),
    ]);
  });

  test('biweekly occurrences use two pay days and clamp short months', () {
    final dates = schedule
        .occurrences(
          expense(
            frequency: ExpenseFrequency.biweekly,
            firstPayDay: 15,
            secondPayDay: 30,
          ),
          DateTime(2024, 2, 1),
          DateTime(2024, 2, 29),
        )
        .toList();

    expect(dates, [DateTime(2024, 2, 15), DateTime(2024, 2, 29)]);
  });

  test('monthly day 31 clamps to the last day of each month', () {
    final dates = schedule
        .occurrences(
          expense(monthlyDay: 31, start: DateTime(2023, 1, 1)),
          DateTime(2023, 1, 1),
          DateTime(2023, 4, 30),
        )
        .toList();

    expect(dates, [
      DateTime(2023, 1, 31),
      DateTime(2023, 2, 28),
      DateTime(2023, 3, 31),
      DateTime(2023, 4, 30),
    ]);
  });

  test('respects start date, end date and inactive definitions', () {
    final dates = schedule
        .occurrences(
          expense(
            monthlyDay: 10,
            start: DateTime(2024, 3, 1),
            end: DateTime(2024, 5, 31),
          ),
          DateTime(2024, 1, 1),
          DateTime(2024, 12, 31),
        )
        .toList();

    expect(dates, [
      DateTime(2024, 3, 10),
      DateTime(2024, 4, 10),
      DateTime(2024, 5, 10),
    ]);
    expect(
      schedule
          .occurrences(
            expense(monthlyDay: 10, active: false),
            DateTime(2024, 1, 1),
            DateTime(2024, 12, 31),
          )
          .toList(),
      isEmpty,
    );
  });

  test('next occurrence returns the first date after the reference', () {
    final next = schedule.nextOccurrence(
      expense(
        frequency: ExpenseFrequency.weekly,
        weeklyDay: DateTime.wednesday,
      ),
      DateTime(2024, 1, 4),
    );

    expect(next, DateTime(2024, 1, 10));
    expect(
      schedule.nextOccurrence(
        expense(
          frequency: ExpenseFrequency.weekly,
          weeklyDay: DateTime.wednesday,
        ),
        DateTime(2024, 1, 3),
      ),
      DateTime(2024, 1, 10),
    );
  });
}
