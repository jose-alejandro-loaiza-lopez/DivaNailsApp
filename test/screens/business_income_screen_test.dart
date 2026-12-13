import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_appointment_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_manicurist_repository.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/fixed_expense.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/variable_expense.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/income/business_income_screen.dart';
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
    final manicuristId = await SqfliteManicuristRepository(
      database,
    ).insert(Manicurist(name: 'Rosa', profitPercentage: 40));
    await SqfliteAppointmentRepository(database).insert(
      Appointment(
        serviceEntries: const [],
        date: today,
        totalPrice: 100000,
        manicuristId: manicuristId,
        manicuristName: 'Rosa',
        payments: [PaymentEntry(method: 'efectivo', amount: 100000)],
      ),
    );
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
      VariableExpense(name: 'Insumos', amountCents: 80000, spentOn: today),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Widget app() => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BusinessIncomeScreen(container: container, appData: AppData.instance),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('shows business income and requires profile before PDF', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);

    expect(find.text('Ingresos'), findsWidgets);
    expect(find.text('Ingresos facturados'), findsWidgets);
    expect(find.text('Recaudado'), findsWidgets);
    expect(find.text('Por recaudar'), findsWidgets);
    expect(find.text('Remuneración del personal'), findsWidgets);
    expect(find.text('Ingreso neto'), findsWidgets);
    expect(find.text('Rosa'), findsOneWidget);
    expect(find.text('Arriendo'), findsNothing);
    expect(find.byType(DashboardGroupedBarChart), findsOneWidget);
    expect(find.byType(DashboardDonutBlock), findsOneWidget);
    expect(tester.widget<AppBar>(find.byType(AppBar)).actions, isNull);

    await tester.tap(find.text('Rango'));
    await settle(tester);
    expect(find.textContaining('Desde:'), findsOneWidget);
    expect(find.textContaining('Hasta:'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Exportar PDF'));
    await settle(tester);
    expect(find.text('Datos del negocio'), findsWidgets);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);
    expect(
      find.widgetWithText(OutlinedButton, 'Exportar Excel'),
      findsOneWidget,
    );
  });

  testWidgets('changes the month from the month picker', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);

    await tester.tap(find.byIcon(Icons.edit_calendar).first);
    await tester.pumpAndSettle();
    expect(find.text('Seleccionar mes'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.chevron_right),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ChoiceChip).at(4));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aceptar'));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Ingresos'), findsWidgets);
  });

  testWidgets('income dashboard stays usable at a narrow width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);

    expect(find.text('Ingresos facturados'), findsWidgets);
    expect(find.text('Remuneración del personal'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
