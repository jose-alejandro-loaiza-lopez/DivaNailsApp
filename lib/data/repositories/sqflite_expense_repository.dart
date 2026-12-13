import '../../domain/entities/fixed_expense.dart';
import '../../domain/entities/fixed_expense_payment.dart';
import '../../domain/entities/variable_expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/services/date_only.dart';
import '../database/app_database.dart';

class SqfliteExpenseRepository implements ExpenseRepository {
  const SqfliteExpenseRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<FixedExpense>> getFixedExpenses({
    bool includeInactive = true,
  }) async {
    final db = await _database.database;
    final maps = await db.query(
      'fixed_expenses',
      where: includeInactive ? null : 'active = 1',
      orderBy: 'active DESC, name COLLATE NOCASE ASC',
    );
    return maps.map(FixedExpense.fromMap).toList();
  }

  @override
  Future<int> insertFixedExpense(FixedExpense expense) async {
    final db = await _database.database;
    return db.insert('fixed_expenses', expense.toMap());
  }

  @override
  Future<int> updateFixedExpense(FixedExpense expense) async {
    final db = await _database.database;
    final map = Map<String, dynamic>.from(expense.toMap())..remove('id');
    map['updated_at'] = DateTime.now().toUtc().toIso8601String();
    return db.update(
      'fixed_expenses',
      map,
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  @override
  Future<int> setFixedExpenseActive(int id, bool active) async {
    final db = await _database.database;
    return db.update(
      'fixed_expenses',
      {
        'active': active ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<int> deleteFixedExpense(int id) async {
    final db = await _database.database;
    return db.delete('fixed_expenses', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> countFixedExpensePayments(int fixedExpenseId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM fixed_expense_payments '
      'WHERE fixed_expense_id = ?',
      [fixedExpenseId],
    );
    return (rows.first['cnt'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<List<FixedExpensePayment>> getFixedPaymentsInRange(
    DateTime from,
    DateTime to,
  ) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT p.*, f.name AS expense_name, f.description AS expense_description
      FROM fixed_expense_payments p
      LEFT JOIN fixed_expenses f ON f.id = p.fixed_expense_id
      WHERE p.paid_on BETWEEN ? AND ?
      ORDER BY p.paid_on DESC, p.id DESC
      ''',
      [formatIsoDate(from), formatIsoDate(to)],
    );
    return rows.map(FixedExpensePayment.fromMap).toList();
  }

  @override
  Future<List<FixedExpensePayment>> getFixedPaymentsByDueDateRange(
    DateTime from,
    DateTime to,
  ) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT p.*, f.name AS expense_name, f.description AS expense_description
      FROM fixed_expense_payments p
      LEFT JOIN fixed_expenses f ON f.id = p.fixed_expense_id
      WHERE p.due_date BETWEEN ? AND ?
      ORDER BY p.due_date ASC
      ''',
      [formatIsoDate(from), formatIsoDate(to)],
    );
    return rows.map(FixedExpensePayment.fromMap).toList();
  }

  @override
  Future<List<FixedExpensePayment>> getFixedPaymentsForExpense(
    int fixedExpenseId,
  ) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT p.*, f.name AS expense_name, f.description AS expense_description
      FROM fixed_expense_payments p
      LEFT JOIN fixed_expenses f ON f.id = p.fixed_expense_id
      WHERE p.fixed_expense_id = ?
      ORDER BY p.due_date DESC
      ''',
      [fixedExpenseId],
    );
    return rows.map(FixedExpensePayment.fromMap).toList();
  }

  @override
  Future<int> insertFixedPayment(FixedExpensePayment payment) async {
    final db = await _database.database;
    return db.insert('fixed_expense_payments', payment.toMap());
  }

  @override
  Future<int> deleteFixedPayment(int id) async {
    final db = await _database.database;
    return db.delete(
      'fixed_expense_payments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<bool> hasFixedPayment(int fixedExpenseId, DateTime dueDate) async {
    final db = await _database.database;
    final rows = await db.query(
      'fixed_expense_payments',
      columns: ['id'],
      where: 'fixed_expense_id = ? AND due_date = ?',
      whereArgs: [fixedExpenseId, formatIsoDate(dueDate)],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<List<VariableExpense>> getVariableExpensesInRange(
    DateTime from,
    DateTime to,
  ) async {
    final db = await _database.database;
    final maps = await db.query(
      'variable_expenses',
      where: 'spent_on BETWEEN ? AND ?',
      whereArgs: [formatIsoDate(from), formatIsoDate(to)],
      orderBy: 'spent_on DESC, id DESC',
    );
    return maps.map(VariableExpense.fromMap).toList();
  }

  @override
  Future<List<VariableExpense>> getAllVariableExpenses() async {
    final db = await _database.database;
    final maps = await db.query(
      'variable_expenses',
      orderBy: 'spent_on DESC, id DESC',
    );
    return maps.map(VariableExpense.fromMap).toList();
  }

  @override
  Future<int> insertVariableExpense(VariableExpense expense) async {
    final db = await _database.database;
    return db.insert('variable_expenses', expense.toMap());
  }

  @override
  Future<int> updateVariableExpense(VariableExpense expense) async {
    final db = await _database.database;
    final map = Map<String, dynamic>.from(expense.toMap())..remove('id');
    map['updated_at'] = DateTime.now().toUtc().toIso8601String();
    return db.update(
      'variable_expenses',
      map,
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  @override
  Future<int> deleteVariableExpense(int id) async {
    final db = await _database.database;
    return db.delete('variable_expenses', where: 'id = ?', whereArgs: [id]);
  }
}
