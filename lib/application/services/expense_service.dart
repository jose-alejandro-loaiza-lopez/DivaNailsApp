import '../../domain/entities/expense_history_item.dart';
import '../../domain/entities/fixed_expense.dart';
import '../../domain/entities/fixed_expense_payment.dart';
import '../../domain/entities/variable_expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/services/date_only.dart';
import '../../domain/services/money.dart';
import '../../domain/services/recurring_expense_schedule.dart';
import '../../domain/services/validators.dart';

class ExpenseDashboard {
  const ExpenseDashboard({
    required this.from,
    required this.to,
    required this.fixedPaidCents,
    required this.variableCents,
    required this.pending,
    required this.history,
  });

  final DateTime from;
  final DateTime to;
  final int fixedPaidCents;
  final int variableCents;
  final List<PendingFixedExpense> pending;
  final List<ExpenseHistoryItem> history;

  Money get fixedPaidMoney => Money.fromCents(fixedPaidCents);
  Money get variableMoney => Money.fromCents(variableCents);
  Money get totalMoney => Money.fromCents(fixedPaidCents + variableCents);
}

/// Application service for fixed and variable expenses.
class ExpenseService {
  ExpenseService(this._repository, this._schedule, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final ExpenseRepository _repository;
  final RecurringExpenseSchedule _schedule;
  final DateTime Function() _clock;

  Future<List<FixedExpense>> loadFixedExpenses({bool includeInactive = true}) =>
      _repository.getFixedExpenses(includeInactive: includeInactive);

  Future<ExpenseDashboard> loadDashboard(DateTime from, DateTime to) async {
    final start = dateOnly(from);
    final end = dateOnly(to);
    final results = await Future.wait<Object>([
      _repository.getFixedExpenses(),
      _repository.getFixedPaymentsInRange(start, end),
      _repository.getVariableExpensesInRange(start, end),
    ]);
    final expenses = results[0] as List<FixedExpense>;
    final payments = results[1] as List<FixedExpensePayment>;
    final variables = results[2] as List<VariableExpense>;

    final today = dateOnly(_clock());
    final windowStart = today.subtract(const Duration(days: 90));
    final windowEnd = today.add(const Duration(days: 45));
    // Match paid occurrences by due date, not by the date the payment was
    // registered. This supports early and late payments correctly.
    final windowPayments = await _repository.getFixedPaymentsByDueDateRange(
      windowStart,
      windowEnd,
    );
    final paidKeys = {
      for (final payment in windowPayments)
        '${payment.fixedExpenseId}|${formatIsoDate(payment.dueDate)}',
    };
    final pending = <PendingFixedExpense>[];
    for (final expense in expenses.where((item) => item.active)) {
      for (final dueDate in _schedule.occurrences(
        expense,
        windowStart,
        windowEnd,
      )) {
        final key = '${expense.id}|${formatIsoDate(dueDate)}';
        if (!paidKeys.contains(key)) {
          pending.add(PendingFixedExpense(expense: expense, dueDate: dueDate));
        }
      }
    }
    pending.sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final history = <ExpenseHistoryItem>[
      for (final payment in payments)
        ExpenseHistoryItem(
          kind: ExpenseKind.fixed,
          sourceId: payment.id ?? 0,
          name: payment.expenseName.isEmpty ? '?' : payment.expenseName,
          description: payment.expenseDescription,
          amountCents: payment.amountCents,
          date: payment.paidOn,
          dueDate: payment.dueDate,
          notes: payment.notes,
        ),
      for (final expense in variables)
        ExpenseHistoryItem(
          kind: ExpenseKind.variable,
          sourceId: expense.id ?? 0,
          name: expense.name,
          description: expense.description,
          amountCents: expense.amountCents,
          date: expense.spentOn,
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return ExpenseDashboard(
      from: start,
      to: end,
      fixedPaidCents: payments.fold(0, (sum, item) => sum + item.amountCents),
      variableCents: variables.fold(0, (sum, item) => sum + item.amountCents),
      pending: pending,
      history: history,
    );
  }

  Future<List<ExpenseHistoryItem>> loadHistory({
    required DateTime from,
    required DateTime to,
    ExpenseKind? kind,
    String query = '',
  }) async {
    final dashboard = await loadDashboard(from, to);
    return dashboard.history.where((item) {
      if (kind != null && item.kind != kind) return false;
      if (query.trim().isEmpty) return true;
      final needle = query.trim().toLowerCase();
      return item.name.toLowerCase().contains(needle) ||
          item.description.toLowerCase().contains(needle) ||
          item.notes.toLowerCase().contains(needle);
    }).toList();
  }

  Future<List<FixedExpensePayment>> loadPaymentsForExpense(
    int fixedExpenseId,
  ) => _repository.getFixedPaymentsForExpense(fixedExpenseId);

  Future<int> countPaymentsForFixed(int fixedExpenseId) =>
      _repository.countFixedExpensePayments(fixedExpenseId);

  Future<FixedExpense> saveFixedExpense(FixedExpense expense) async {
    _validateFixed(expense);
    final id = expense.id;
    if (id == null) {
      final inserted = await _repository.insertFixedExpense(expense);
      return expense.copyWith(id: inserted);
    }
    final updated = await _repository.updateFixedExpense(expense);
    if (updated == 0) {
      throw const ValidationException('El gasto ya no existe');
    }
    return expense;
  }

  Future<void> setFixedExpenseActive(int id, bool active) =>
      _repository.setFixedExpenseActive(id, active);

  Future<void> deleteFixedExpense(int id) async {
    final payments = await _repository.countFixedExpensePayments(id);
    if (payments > 0) {
      throw const ValidationException(
        'No se puede eliminar un gasto fijo con pagos registrados',
      );
    }
    await _repository.deleteFixedExpense(id);
  }

  Future<VariableExpense> saveVariableExpense(VariableExpense expense) async {
    _validateVariable(expense);
    final id = expense.id;
    if (id == null) {
      final inserted = await _repository.insertVariableExpense(expense);
      return expense.copyWith(id: inserted);
    }
    final updated = await _repository.updateVariableExpense(expense);
    if (updated == 0) {
      throw const ValidationException('El gasto ya no existe');
    }
    return expense;
  }

  Future<void> deleteVariableExpense(int id) =>
      _repository.deleteVariableExpense(id);

  Future<FixedExpensePayment> recordFixedPayment({
    required FixedExpense expense,
    required DateTime dueDate,
    required DateTime paidOn,
    required int amountCents,
    String notes = '',
  }) async {
    if (expense.id == null) {
      throw const ValidationException('El gasto fijo aún no está guardado');
    }
    if (amountCents < 0) {
      throw const ValidationException(
        'El valor del gasto no puede ser negativo',
      );
    }
    final exists = await _repository.hasFixedPayment(expense.id!, dueDate);
    if (exists) {
      throw const ValidationException('Ya existe un pago para esta fecha');
    }
    final payment = FixedExpensePayment(
      fixedExpenseId: expense.id!,
      dueDate: dateOnly(dueDate),
      paidOn: dateOnly(paidOn),
      amountCents: amountCents,
      notes: notes.trim(),
      expenseName: expense.name,
      expenseDescription: expense.description,
    );
    final id = await _repository.insertFixedPayment(payment);
    return payment.copyWith(id: id);
  }

  Future<void> deleteFixedPayment(int id) => _repository.deleteFixedPayment(id);

  void _validateFixed(FixedExpense expense) {
    if (expense.name.trim().isEmpty) {
      throw const ValidationException('El nombre del gasto es obligatorio');
    }
    if (expense.amountCents < 0) {
      throw const ValidationException(
        'El valor del gasto no puede ser negativo',
      );
    }
    if (expense.endDate != null &&
        dateOnly(expense.endDate!).isBefore(dateOnly(expense.startDate))) {
      throw const ValidationException(
        'La fecha final no puede ser anterior a la inicial',
      );
    }
    switch (expense.frequency) {
      case ExpenseFrequency.weekly:
        if (expense.weeklyDay == null ||
            expense.weeklyDay! < 1 ||
            expense.weeklyDay! > 7) {
          throw const ValidationException('Selecciona el día de pago semanal');
        }
      case ExpenseFrequency.biweekly:
        final first = expense.firstPayDay;
        final second = expense.secondPayDay;
        if (first == null ||
            second == null ||
            first < 1 ||
            second < 1 ||
            first > 31 ||
            second > 31 ||
            first == second) {
          throw const ValidationException(
            'Configura dos días de pago quincenales diferentes',
          );
        }
      case ExpenseFrequency.monthly:
        if (expense.monthlyDay == null ||
            expense.monthlyDay! < 1 ||
            expense.monthlyDay! > 31) {
          throw const ValidationException('Selecciona el día de pago mensual');
        }
    }
  }

  void _validateVariable(VariableExpense expense) {
    if (expense.name.trim().isEmpty) {
      throw const ValidationException('El nombre del gasto es obligatorio');
    }
    if (expense.amountCents < 0) {
      throw const ValidationException(
        'El valor del gasto no puede ser negativo',
      );
    }
  }
}
