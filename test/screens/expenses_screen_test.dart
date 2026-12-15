import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/domain/entities/fixed_expense.dart';
import 'package:diva_nails/domain/entities/variable_expense.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/expenses/expenses_screen.dart';
import 'package:diva_nails/services/app_data.dart';
import 'package:diva_nails/services/time_config.dart';
import 'package:diva_nails/widgets/dashboard/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late AppContainer container;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    container = AppContainer(database: database);
    final today = TimeConfig.today();
    final fixed = await container.expenses.saveFixedExpense(
      FixedExpense(
        name: 'Arriendo',
        amountCents: 500000,
        frequency: ExpenseFrequency.monthly,
        monthlyDay: today.day,
        startDate: DateTime(today.year, today.month),
      ),
    );
    await container.expenses.recordFixedPayment(
      expense: fixed,
      dueDate: today,
      paidOn: today,
      amountCents: 500000,
    );
    await container.expenses.saveVariableExpense(
      VariableExpense(
        name: 'Insumos',
        amountCents: 40000,
        quantity: 2,
        spentOn: today,
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Widget app() => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: ExpensesScreen(container: container, appData: AppData.instance),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('shows the dashboard and opens expense dialogs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);

    expect(find.text('Gastos'), findsWidgets);
    expect(find.text('Fijos pagados'), findsOneWidget);
    expect(find.text('Gasto total'), findsWidgets);
    expect(find.text('Arriendo'), findsWidgets);
    expect(find.text('Por pagar'), findsOneWidget);
    expect(find.byType(DashboardGroupedBarChart), findsOneWidget);
    expect(find.byType(DashboardDonutBlock), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Gasto fijo'));
    await settle(tester);
    expect(find.text('Gasto fijo'), findsWidgets);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Gasto variable'));
    await settle(tester);
    expect(find.text('Gasto variable'), findsWidgets);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Ver historial'));
    await settle(tester);
    expect(find.text('Historial de gastos'), findsOneWidget);
    expect(find.text('Insumos'), findsWidgets);
    expect(find.textContaining('2 unidades'), findsWidgets);
    await tester.tap(find.text('Cerrar'));
    await settle(tester);
  });

  testWidgets('expense dashboard stays usable at a narrow width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);

    expect(find.text('Fijos pagados'), findsOneWidget);
    expect(find.text('Por pagar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
