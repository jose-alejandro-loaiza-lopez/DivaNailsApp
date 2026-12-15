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
    this.unitPriceCents,
    this.quantity = 1,
    required this.date,
    this.dueDate,
    this.notes = '',
    this.createdAt,
  });

  final ExpenseKind kind;
  final int sourceId;
  final String name;
  final String description;

  /// Total amount charged for the expense (unit price × quantity for variable
  /// expenses).
  final int amountCents;

  /// Unit price for variable expenses. Fixed payments leave this null and use
  /// [amountCents] as the paid amount.
  final int? unitPriceCents;
  final int quantity;
  final DateTime date;
  final DateTime? dueDate;
  final String notes;
  final DateTime? createdAt;

  Money get amountMoney => Money.fromCents(amountCents);

  double get amount => amountMoney.amount;

  Money get unitPriceMoney => Money.fromCents(unitPriceCents ?? amountCents);

  bool get hasUnitBreakdown =>
      kind == ExpenseKind.variable && quantity > 1 && unitPriceCents != null;

  /// Newest payments/expenses first. When the calendar date matches, the most
  /// recently registered record wins, so the last payment shows at the top.
  static int newestFirst(ExpenseHistoryItem a, ExpenseHistoryItem b) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) return byDate;
    final aCreated = a.createdAt;
    final bCreated = b.createdAt;
    if (aCreated != null && bCreated != null) {
      final byCreated = bCreated.compareTo(aCreated);
      if (byCreated != 0) return byCreated;
    }
    if (a.kind != b.kind) return a.kind.index.compareTo(b.kind.index);
    return b.sourceId.compareTo(a.sourceId);
  }
}

/// A scheduled fixed-expense occurrence that has not been paid yet.
class PendingFixedExpense {
  const PendingFixedExpense({required this.expense, required this.dueDate});

  final FixedExpense expense;
  final DateTime dueDate;

  bool isOverdue(DateTime today) => dueDate.isBefore(dateOnly(today));
}
