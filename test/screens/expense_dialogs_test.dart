import 'dart:async';

import 'package:diva_nails/application/services/business_profile_service.dart';
import 'package:diva_nails/application/services/expense_service.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_business_profile_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_expense_repository.dart';
import 'package:diva_nails/domain/entities/business_profile.dart';
import 'package:diva_nails/domain/entities/fixed_expense.dart';
import 'package:diva_nails/domain/services/recurring_expense_schedule.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/expenses/fixed_expense_dialog.dart';
import 'package:diva_nails/screens/expenses/fixed_expenses_manager_dialog.dart';
import 'package:diva_nails/screens/expenses/fixed_expense_payment_dialog.dart';
import 'package:diva_nails/screens/expenses/variable_expense_dialog.dart';
import 'package:diva_nails/screens/income/business_profile_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late ExpenseService expenses;
  late BusinessProfileService profiles;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    expenses = ExpenseService(
      SqfliteExpenseRepository(database),
      const RecurringExpenseSchedule(),
    );
    profiles = BusinessProfileService(
      SqfliteBusinessProfileRepository(database),
    );
    final fixed = await expenses.saveFixedExpense(
      FixedExpense(
        name: 'Arriendo',
        amountCents: 500000,
        frequency: ExpenseFrequency.monthly,
        monthlyDay: 1,
        startDate: DateTime(2024, 1, 1),
      ),
    );
    await expenses.setFixedExpenseActive(fixed.id!, false);
  });

  tearDown(() async {
    await database.close();
  });

  Future<BuildContext> host(WidgetTester tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            captured = context;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    return captured;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('fixed expense dialog validates and changes frequency fields', (
    tester,
  ) async {
    final context = await host(tester);
    unawaited(showFixedExpenseDialog(context, service: expenses));
    await tester.pumpAndSettle();

    expect(find.text('Gasto fijo'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe el nombre del gasto.'), findsOneWidget);

    await tester.tap(find.text('Mensual'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semanal').last);
    await tester.pumpAndSettle();
    expect(find.text('Día de la semana'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });

  testWidgets('variable expense dialog renders and cancels', (tester) async {
    final context = await host(tester);
    unawaited(showVariableExpenseDialog(context, service: expenses));
    await tester.pumpAndSettle();

    expect(find.text('Gasto variable'), findsOneWidget);
    expect(find.text('Nombre'), findsOneWidget);
    expect(find.text('Valor'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Insumos');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });

  testWidgets('fixed payment dialog shows the occurrence and amount', (
    tester,
  ) async {
    final context = await host(tester);
    unawaited(
      showFixedExpensePaymentDialog(
        context,
        service: expenses,
        expense: FixedExpense(
          id: 1,
          name: 'Arriendo',
          amountCents: 500000,
          frequency: ExpenseFrequency.monthly,
          monthlyDay: 1,
          startDate: DateTime(2024, 1, 1),
        ),
        dueDate: DateTime(2024, 6, 1),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Registrar pago'), findsOneWidget);
    expect(find.text('Arriendo'), findsOneWidget);
    expect(find.textContaining('Vencimiento'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });

  testWidgets('business profile dialog validates required fields', (
    tester,
  ) async {
    final context = await host(tester);
    unawaited(
      showBusinessProfileDialog(
        context,
        service: profiles,
        profile: const BusinessProfile(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Datos del negocio'), findsOneWidget);
    await tester.tap(find.text('Guardar datos'));
    await tester.pumpAndSettle();
    expect(find.text('Completa los campos obligatorios.'), findsWidgets);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });

  testWidgets('fixed expenses manager lists active and inactive definitions', (
    tester,
  ) async {
    final context = await host(tester);
    unawaited(showFixedExpensesManagerDialog(context, service: expenses));
    await settle(tester);

    expect(find.text('Gastos fijos'), findsOneWidget);
    expect(find.text('Arriendo'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await settle(tester);
  });
}
