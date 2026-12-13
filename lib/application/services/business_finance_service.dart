import '../../domain/entities/business_finance_report.dart';
import '../../domain/entities/fixed_expense_payment.dart';
import '../../domain/entities/variable_expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/services/business_finance_calculator.dart';
import 'stats_service.dart';

class BusinessFinanceService {
  BusinessFinanceService(this._stats, this._expenses, this._calculator);

  final StatsService _stats;
  final ExpenseRepository _expenses;
  final BusinessFinanceCalculator _calculator;

  Future<BusinessFinanceReport> load(
    DateTime from,
    DateTime to, {
    bool refreshCatalogs = false,
  }) async {
    final snapshot = await _stats.load(
      from,
      to,
      refreshCatalogs: refreshCatalogs,
    );
    final results = await Future.wait<Object>([
      _expenses.getFixedPaymentsInRange(from, to),
      _expenses.getVariableExpensesInRange(from, to),
    ]);
    return _calculator.calculate(
      from: from,
      to: to,
      appointments: snapshot.appointments,
      manicurists: snapshot.manicurists,
      fixedPayments: results[0] as List<FixedExpensePayment>,
      variableExpenses: results[1] as List<VariableExpense>,
    );
  }
}
