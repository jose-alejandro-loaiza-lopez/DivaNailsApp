import '../services/date_only.dart';
import '../services/money.dart';

/// A real payment registered for one occurrence of a [FixedExpense].
class FixedExpensePayment {
  const FixedExpensePayment({
    this.id,
    required this.fixedExpenseId,
    required this.dueDate,
    required this.paidOn,
    required this.amountCents,
    this.notes = '',
    this.expenseName = '',
    this.expenseDescription = '',
    this.createdAt,
  });

  final int? id;
  final int fixedExpenseId;
  final DateTime dueDate;
  final DateTime paidOn;
  final int amountCents;
  final String notes;
  final DateTime? createdAt;

  /// Joined fields used by read models; not stored in the payments table.
  final String expenseName;
  final String expenseDescription;

  Money get amountMoney => Money.fromCents(amountCents);

  double get amount => amountMoney.amount;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'fixed_expense_id': fixedExpenseId,
      'due_date': formatIsoDate(dueDate),
      'paid_on': formatIsoDate(paidOn),
      'amount_cents': amountCents,
      'notes': notes,
    };
  }

  factory FixedExpensePayment.fromMap(Map<String, dynamic> map) {
    return FixedExpensePayment(
      id: map['id'] as int?,
      fixedExpenseId: (map['fixed_expense_id'] as num?)?.toInt() ?? 0,
      dueDate: parseIsoDate(map['due_date']),
      paidOn: parseIsoDate(map['paid_on']),
      amountCents: (map['amount_cents'] as num?)?.toInt() ?? 0,
      notes: (map['notes'] as String?) ?? '',
      expenseName: (map['expense_name'] as String?) ?? '',
      expenseDescription: (map['expense_description'] as String?) ?? '',
      createdAt: parseStoredTimestamp(map['created_at']),
    );
  }

  FixedExpensePayment copyWith({
    int? id,
    int? fixedExpenseId,
    DateTime? dueDate,
    DateTime? paidOn,
    int? amountCents,
    String? notes,
    String? expenseName,
    String? expenseDescription,
    DateTime? createdAt,
  }) {
    return FixedExpensePayment(
      id: id ?? this.id,
      fixedExpenseId: fixedExpenseId ?? this.fixedExpenseId,
      dueDate: dueDate ?? this.dueDate,
      paidOn: paidOn ?? this.paidOn,
      amountCents: amountCents ?? this.amountCents,
      notes: notes ?? this.notes,
      expenseName: expenseName ?? this.expenseName,
      expenseDescription: expenseDescription ?? this.expenseDescription,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
