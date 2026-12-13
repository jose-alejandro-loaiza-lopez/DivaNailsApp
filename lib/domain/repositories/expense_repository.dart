import '../entities/fixed_expense.dart';
import '../entities/fixed_expense_payment.dart';
import '../entities/variable_expense.dart';

abstract interface class ExpenseRepository {
  Future<List<FixedExpense>> getFixedExpenses({bool includeInactive = true});

  Future<int> insertFixedExpense(FixedExpense expense);

  Future<int> updateFixedExpense(FixedExpense expense);

  Future<int> setFixedExpenseActive(int id, bool active);

  Future<int> deleteFixedExpense(int id);

  Future<int> countFixedExpensePayments(int fixedExpenseId);

  Future<List<FixedExpensePayment>> getFixedPaymentsInRange(
    DateTime from,
    DateTime to,
  );

  Future<List<FixedExpensePayment>> getFixedPaymentsByDueDateRange(
    DateTime from,
    DateTime to,
  );

  Future<List<FixedExpensePayment>> getFixedPaymentsForExpense(
    int fixedExpenseId,
  );

  Future<int> insertFixedPayment(FixedExpensePayment payment);

  Future<int> deleteFixedPayment(int id);

  Future<bool> hasFixedPayment(int fixedExpenseId, DateTime dueDate);

  Future<List<VariableExpense>> getVariableExpensesInRange(
    DateTime from,
    DateTime to,
  );

  Future<List<VariableExpense>> getAllVariableExpenses();

  Future<int> insertVariableExpense(VariableExpense expense);

  Future<int> updateVariableExpense(VariableExpense expense);

  Future<int> deleteVariableExpense(int id);
}
