import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_business_profile_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_expense_repository.dart';
import 'package:diva_nails/domain/entities/business_profile.dart';
import 'package:diva_nails/domain/entities/fixed_expense.dart';
import 'package:diva_nails/domain/entities/fixed_expense_payment.dart';
import 'package:diva_nails/domain/entities/variable_expense.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late SqfliteExpenseRepository expenses;
  late SqfliteBusinessProfileRepository profiles;

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    expenses = SqfliteExpenseRepository(database);
    profiles = SqfliteBusinessProfileRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('persists and queries fixed expenses', () async {
    final id = await expenses.insertFixedExpense(
      FixedExpense(
        name: 'Arriendo',
        description: 'Local',
        amountCents: 500000,
        frequency: ExpenseFrequency.monthly,
        monthlyDay: 1,
        startDate: DateTime(2024, 1, 1),
      ),
    );
    final all = await expenses.getFixedExpenses();
    expect(all.single.id, id);
    expect(all.single.name, 'Arriendo');
    expect(all.single.amountCents, 500000);

    await expenses.setFixedExpenseActive(id, false);
    expect(await expenses.getFixedExpenses(includeInactive: false), isEmpty);
    expect((await expenses.getFixedExpenses()).single.active, isFalse);
  });

  test('stores payments and prevents duplicate occurrences', () async {
    final id = await expenses.insertFixedExpense(
      FixedExpense(
        name: 'Internet',
        amountCents: 120000,
        frequency: ExpenseFrequency.monthly,
        monthlyDay: 5,
        startDate: DateTime(2024, 1, 1),
      ),
    );
    final payment = FixedExpensePayment(
      fixedExpenseId: id,
      dueDate: DateTime(2024, 6, 5),
      paidOn: DateTime(2024, 6, 6),
      amountCents: 120000,
      notes: 'Pagado',
    );
    await expenses.insertFixedPayment(payment);

    expect(await expenses.countFixedExpensePayments(id), 1);
    expect(await expenses.hasFixedPayment(id, DateTime(2024, 6, 5)), isTrue);
    final range = await expenses.getFixedPaymentsInRange(
      DateTime(2024, 6, 1),
      DateTime(2024, 6, 30),
    );
    expect(range.single.expenseName, 'Internet');
    expect(range.single.notes, 'Pagado');
    expect(
      await expenses.getFixedPaymentsByDueDateRange(
        DateTime(2024, 6, 1),
        DateTime(2024, 6, 30),
      ),
      hasLength(1),
    );

    await expectLater(
      expenses.insertFixedPayment(payment),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('persists variable expenses and filters by date', () async {
    final id = await expenses.insertVariableExpense(
      VariableExpense(
        name: 'Esmaltes',
        description: 'Insumos',
        amountCents: 13000,
        quantity: 2,
        spentOn: DateTime(2024, 6, 10),
      ),
    );
    expect(id, greaterThan(0));
    final stored = await expenses.getVariableExpensesInRange(
      DateTime(2024, 6, 1),
      DateTime(2024, 6, 30),
    );
    expect(stored, hasLength(1));
    expect(stored.single.unitPriceCents, 13000);
    expect(stored.single.quantity, 2);
    expect(stored.single.totalCents, 26000);
    expect(
      await expenses.getVariableExpensesInRange(
        DateTime(2024, 7, 1),
        DateTime(2024, 7, 31),
      ),
      isEmpty,
    );

    await expenses.updateVariableExpense(
      VariableExpense(
        id: id,
        name: 'Esmaltes',
        description: 'Insumos',
        amountCents: 90000,
        quantity: 3,
        spentOn: DateTime(2024, 6, 10),
      ),
    );
    final updated = (await expenses.getAllVariableExpenses()).single;
    expect(updated.amountCents, 90000);
    expect(updated.quantity, 3);
    expect(updated.totalCents, 270000);

    await expenses.deleteVariableExpense(id);
    expect(await expenses.getAllVariableExpenses(), isEmpty);
  });

  test('saves and reads the single business profile', () async {
    await profiles.save(
      const BusinessProfile(
        legalName: 'Diva Nails SAS',
        taxId: '900123456',
        representativeName: 'Ana Perez',
        email: 'ana@example.com',
      ),
    );

    final profile = await profiles.get();
    expect(profile?.legalName, 'Diva Nails SAS');
    expect(profile?.taxId, '900123456');
    expect(profile?.currencyCode, 'COP');

    await profiles.save(profile!.copyWith(legalName: 'Diva Nails Renovada'));
    expect((await profiles.get())?.legalName, 'Diva Nails Renovada');
  });
}
