import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/screens/expenses/expenses_controller.dart';
import 'package:diva_nails/screens/income/business_income_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late AppContainer container;

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    container = AppContainer(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('expense controller navigates months and loads the dashboard', () async {
    final controller = ExpensesController(
      container.expenses,
      clock: () => DateTime(2024, 6, 15),
    );
    addTearDown(controller.dispose);
    await controller.initialize();

    expect(controller.loading, isFalse);
    expect(controller.dashboard, isNotNull);
    expect(controller.month, DateTime(2024, 6));
    expect(controller.to, DateTime(2024, 6, 30));

    controller.previousMonth();
    await controller.refresh();
    expect(controller.month, DateTime(2024, 5));

    controller.nextMonth();
    controller.nextMonth();
    await controller.refresh();
    expect(controller.month, DateTime(2024, 7));

    controller.currentMonth();
    await controller.refresh();
    expect(controller.month, DateTime(2024, 6));

    controller.selectMonth(DateTime(2024, 2, 20));
    await controller.refresh();
    expect(controller.month, DateTime(2024, 2));
    expect(controller.to, DateTime(2024, 2, 29));
  });

  test('income controller switches between month and range modes', () async {
    final controller = BusinessIncomeController(
      container.businessFinance,
      clock: () => DateTime(2024, 6, 15),
    );
    addTearDown(controller.dispose);
    await controller.initialize();

    expect(controller.loading, isFalse);
    expect(controller.report, isNotNull);
    expect(controller.mode, IncomeDateMode.month);
    expect(controller.from, DateTime(2024, 6, 1));
    expect(controller.to, DateTime(2024, 6, 30));

    controller.selectMode(IncomeDateMode.range);
    expect(controller.mode, IncomeDateMode.range);

    controller.setTo(DateTime(2024, 7, 20));
    controller.setFrom(DateTime(2024, 7, 10));
    await controller.refresh();
    expect(controller.from, DateTime(2024, 7, 10));
    expect(controller.to, DateTime(2024, 7, 20));

    controller.selectMonth(DateTime(2024, 2, 1));
    await controller.refresh();
    expect(controller.mode, IncomeDateMode.month);
    expect(controller.to, DateTime(2024, 2, 29));

    controller.previousMonth();
    await controller.refresh();
    expect(controller.month, DateTime(2024, 1));
    controller.nextMonth();
    await controller.refresh();
    expect(controller.month, DateTime(2024, 2));
  });
}
