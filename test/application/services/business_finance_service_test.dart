import 'package:diva_nails/application/services/business_finance_service.dart';
import 'package:diva_nails/application/services/stats_service.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_appointment_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_client_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_expense_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_manicurist_repository.dart';
import 'package:diva_nails/data/repositories/sqflite_service_repository.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/fixed_expense_payment.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/variable_expense.dart';
import 'package:diva_nails/domain/services/business_finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late BusinessFinanceService service;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    final appointmentRepository = SqfliteAppointmentRepository(database);
    final manicuristRepository = SqfliteManicuristRepository(database);
    final serviceRepository = SqfliteServiceRepository(database);
    final clientRepository = SqfliteClientRepository(database);
    final expenseRepository = SqfliteExpenseRepository(database);
    final manicuristId = await manicuristRepository.insert(
      Manicurist(name: 'Rosa', profitPercentage: 40),
    );
    await appointmentRepository.insert(
      Appointment(
        serviceEntries: const [],
        date: DateTime(2024, 6, 10),
        totalPrice: 100000,
        manicuristId: manicuristId,
        manicuristName: 'Rosa',
      ),
    );
    await expenseRepository.insertFixedPayment(
      FixedExpensePayment(
        fixedExpenseId: 1,
        dueDate: DateTime(2024, 6, 1),
        paidOn: DateTime(2024, 6, 1),
        amountCents: 20000,
      ),
    );
    await expenseRepository.insertVariableExpense(
      VariableExpense(
        name: 'Insumos',
        amountCents: 10000,
        spentOn: DateTime(2024, 6, 15),
      ),
    );
    service = BusinessFinanceService(
      StatsService(
        appointmentRepository,
        manicuristRepository,
        serviceRepository,
        clientRepository,
      ),
      expenseRepository,
      const BusinessFinanceCalculator(),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('loads a complete business finance report', () async {
    final report = await service.load(
      DateTime(2024, 6, 1),
      DateTime(2024, 6, 30),
    );

    expect(report.grossCents, 10000000);
    expect(report.manicuristPayCents, 4000000);
    expect(report.fixedExpensesCents, 20000);
    expect(report.variableExpensesCents, 10000);
    expect(report.netIncomeCents, 5970000);
    expect(report.appointmentCount, 1);
    expect(report.fixedExpenses, hasLength(1));
    expect(report.variableExpenses.single.name, 'Insumos');
  });
}
