import 'package:diva_nails/application/services/expense_service.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_expense_repository.dart';
import 'package:diva_nails/domain/entities/expense_history_item.dart';
import 'package:diva_nails/domain/entities/fixed_expense.dart';
import 'package:diva_nails/domain/entities/variable_expense.dart';
import 'package:diva_nails/domain/services/recurring_expense_schedule.dart';
import 'package:diva_nails/domain/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late SqfliteExpenseRepository repository;
  late ExpenseService service;

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    repository = SqfliteExpenseRepository(database);
    service = ExpenseService(
      repository,
      const RecurringExpenseSchedule(),
      clock: () => DateTime(2024, 6, 15),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'dashboard combines fixed payments, variables and pending items',
    () async {
      final fixed = await service.saveFixedExpense(
        FixedExpense(
          name: 'Arriendo',
          amountCents: 500000,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 1,
          startDate: DateTime(2024, 1, 1),
        ),
      );
      await service.recordFixedPayment(
        expense: fixed,
        dueDate: DateTime(2024, 6, 1),
        paidOn: DateTime(2024, 6, 2),
        amountCents: 500000,
      );
      await service.saveVariableExpense(
        VariableExpense(
          name: 'Insumos',
          amountCents: 40000,
          quantity: 2,
          spentOn: DateTime(2024, 6, 10),
        ),
      );

      final dashboard = await service.loadDashboard(
        DateTime(2024, 6, 1),
        DateTime(2024, 6, 30),
      );

      expect(dashboard.fixedPaidCents, 500000);
      expect(dashboard.variableCents, 80000);
      expect(dashboard.totalMoney.cents, 580000);
      expect(dashboard.history, hasLength(2));
      final variableItem = dashboard.history.singleWhere(
        (item) => item.kind == ExpenseKind.variable,
      );
      expect(variableItem.amountCents, 80000);
      expect(variableItem.unitPriceCents, 40000);
      expect(variableItem.quantity, 2);
      expect(variableItem.hasUnitBreakdown, isTrue);
      expect(dashboard.pending, isNotEmpty);
      expect(
        dashboard.pending.where((item) => item.dueDate == DateTime(2024, 7, 1)),
        hasLength(1),
      );
      expect(dashboard.trend, hasLength(6));
      expect(dashboard.trend.last.month, DateTime(2024, 6, 1));
      expect(dashboard.trend.last.fixedCents, 500000);
      expect(dashboard.trend.last.variableCents, 80000);
      expect(dashboard.trend.first.totalMoney.cents, 0);
      expect(dashboard.pendingMoney.cents, greaterThan(0));
    },
  );

  test(
    'blocks duplicate payments and deleting a fixed expense with history',
    () async {
      final fixed = await service.saveFixedExpense(
        FixedExpense(
          name: 'Internet',
          amountCents: 120000,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 5,
          startDate: DateTime(2024, 1, 1),
        ),
      );
      await service.recordFixedPayment(
        expense: fixed,
        dueDate: DateTime(2024, 6, 5),
        paidOn: DateTime(2024, 6, 5),
        amountCents: 120000,
      );

      await expectLater(
        service.recordFixedPayment(
          expense: fixed,
          dueDate: DateTime(2024, 6, 5),
          paidOn: DateTime(2024, 6, 6),
          amountCents: 120000,
        ),
        throwsA(
          isA<ValidationException>().having(
            (error) => error.message,
            'message',
            contains('Ya existe'),
          ),
        ),
      );
      await expectLater(
        service.deleteFixedExpense(fixed.id!),
        throwsA(
          isA<ValidationException>().having(
            (error) => error.message,
            'message',
            contains('pagos registrados'),
          ),
        ),
      );
    },
  );

  test('validates required schedule fields', () async {
    await expectLater(
      service.saveFixedExpense(
        FixedExpense(
          name: '',
          amountCents: 100,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 1,
          startDate: DateTime(2024, 1, 1),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.saveFixedExpense(
        FixedExpense(
          name: 'Quincenal',
          amountCents: 100,
          frequency: ExpenseFrequency.biweekly,
          firstPayDay: 15,
          startDate: DateTime(2024, 1, 1),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.saveFixedExpense(
        FixedExpense(
          name: 'Semanal',
          amountCents: 100,
          frequency: ExpenseFrequency.weekly,
          startDate: DateTime(2024, 1, 1),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.saveFixedExpense(
        FixedExpense(
          name: 'Mensual',
          amountCents: 100,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 1,
          startDate: DateTime(2024, 1, 1),
          endDate: DateTime(2023, 12, 31),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.saveFixedExpense(
        FixedExpense(
          name: 'Negativo',
          amountCents: -1,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 1,
          startDate: DateTime(2024, 1, 1),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.saveVariableExpense(
        VariableExpense(
          name: '',
          amountCents: 100,
          spentOn: DateTime(2024, 6, 1),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.saveVariableExpense(
        VariableExpense(
          name: 'Unidades inválidas',
          amountCents: 100,
          quantity: 0,
          spentOn: DateTime(2024, 6, 1),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('filters history, toggles schedules and deletes variables', () async {
    final fixed = await service.saveFixedExpense(
      FixedExpense(
        name: 'Internet',
        amountCents: 120000,
        frequency: ExpenseFrequency.monthly,
        monthlyDay: 5,
        startDate: DateTime(2024, 1, 1),
      ),
    );
    await service.recordFixedPayment(
      expense: fixed,
      dueDate: DateTime(2024, 6, 5),
      paidOn: DateTime(2024, 6, 5),
      amountCents: 120000,
    );
    final variable = await service.saveVariableExpense(
      VariableExpense(
        name: 'Esmaltes',
        description: 'Insumos',
        amountCents: 50000,
        spentOn: DateTime(2024, 6, 10),
      ),
    );

    final fixedHistory = await service.loadHistory(
      from: DateTime(2024, 6, 1),
      to: DateTime(2024, 6, 30),
      kind: ExpenseKind.fixed,
    );
    expect(fixedHistory.single.name, 'Internet');
    final search = await service.loadHistory(
      from: DateTime(2024, 6, 1),
      to: DateTime(2024, 6, 30),
      query: 'esmal',
    );
    expect(search.single.name, 'Esmaltes');

    await service.setFixedExpenseActive(fixed.id!, false);
    expect(await service.loadFixedExpenses(includeInactive: false), isEmpty);

    await service.deleteVariableExpense(variable.id!);
    expect(
      await service.loadHistory(
        from: DateTime(2024, 6, 1),
        to: DateTime(2024, 6, 30),
        kind: ExpenseKind.variable,
      ),
      isEmpty,
    );
  });

  test(
    'history shows the most recent payment first, including same-day ties',
    () async {
      final rent = await service.saveFixedExpense(
        FixedExpense(
          name: 'Arriendo',
          amountCents: 500000,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 1,
          startDate: DateTime(2024, 1, 1),
        ),
      );
      final internet = await service.saveFixedExpense(
        FixedExpense(
          name: 'Internet',
          amountCents: 120000,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 2,
          startDate: DateTime(2024, 1, 1),
        ),
      );
      await service.recordFixedPayment(
        expense: rent,
        dueDate: DateTime(2024, 6, 1),
        paidOn: DateTime(2024, 6, 2),
        amountCents: 500000,
      );
      await service.recordFixedPayment(
        expense: internet,
        dueDate: DateTime(2024, 6, 2),
        paidOn: DateTime(2024, 6, 2),
        amountCents: 120000,
      );
      await service.recordFixedPayment(
        expense: rent,
        dueDate: DateTime(2024, 7, 1),
        paidOn: DateTime(2024, 6, 5),
        amountCents: 500000,
      );

      final history = await service.loadHistory(
        from: DateTime(2024, 6, 1),
        to: DateTime(2024, 6, 30),
      );

      expect(history, hasLength(3));
      expect(history.first.date, DateTime(2024, 6, 5));
      expect(history.first.name, 'Arriendo');
      expect(history[1].date, DateTime(2024, 6, 2));
      expect(history[1].name, 'Internet');
      expect(history[2].date, DateTime(2024, 6, 2));
      expect(history[2].name, 'Arriendo');
    },
  );

  test('rejects negative payment amounts', () async {
    final fixed = await service.saveFixedExpense(
      FixedExpense(
        name: 'Internet',
        amountCents: 120000,
        frequency: ExpenseFrequency.monthly,
        monthlyDay: 5,
        startDate: DateTime(2024, 1, 1),
      ),
    );
    await expectLater(
      service.recordFixedPayment(
        expense: fixed,
        dueDate: DateTime(2024, 6, 5),
        paidOn: DateTime(2024, 6, 5),
        amountCents: -1,
      ),
      throwsA(isA<ValidationException>()),
    );
  });
}
