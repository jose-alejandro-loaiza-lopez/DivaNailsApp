import '../services/date_only.dart';
import '../services/money.dart';
import 'fixed_expense.dart';

enum ExpenseKind { fixed, variable }

/// Read model used by both the recent list and the complete history.
class ExpenseHistoryItem {
  const ExpenseHistoryItem({
    required this.kind,
    required this.sourceId,
    required this.name,
    this.description = '',
    required this.amountCents,
    required this.date,
    this.dueDate,
    this.notes = '',
  });

  final ExpenseKind kind;
  final int sourceId;
  final String name;
  final String description;
  final int amountCents;
  final DateTime date;
  final DateTime? dueDate;
  final String notes;

  Money get amountMoney => Money.fromCents(amountCents);

  double get amount => amountMoney.amount;
}

/// A scheduled fixed-expense occurrence that has not been paid yet.
class PendingFixedExpense {
  const PendingFixedExpense({required this.expense, required this.dueDate});

  final FixedExpense expense;
  final DateTime dueDate;

  bool isOverdue(DateTime today) => dueDate.isBefore(dateOnly(today));
}
