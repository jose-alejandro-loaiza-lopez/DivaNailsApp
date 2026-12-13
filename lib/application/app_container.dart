import '../data/database/app_database.dart';
import '../data/database/database_backup_service.dart';
import '../data/database/database_integrity_service.dart';
import '../data/database/database_location_service.dart';
import '../data/repositories/sqflite_appointment_repository.dart';
import '../data/repositories/sqflite_business_profile_repository.dart';
import '../data/repositories/sqflite_client_repository.dart';
import '../data/repositories/sqflite_expense_repository.dart';
import '../data/repositories/sqflite_manicurist_repository.dart';
import '../data/repositories/sqflite_service_repository.dart';
import '../domain/services/business_finance_calculator.dart';
import '../domain/services/recurring_expense_schedule.dart';
import 'services/business_finance_service.dart';
import 'services/business_income_pdf_service.dart';
import 'services/business_income_xlsx_service.dart';
import 'services/business_profile_service.dart';
import 'services/client_service.dart';
import 'services/expense_service.dart';
import 'services/manicurist_service.dart';
import 'services/report_service.dart';
import 'services/schedule_service.dart';
import 'services/service_catalog_service.dart';
import 'services/stats_service.dart';

/// Composition root: wires the data implementations to the application
/// services. Widgets receive only services, never SQLite.
class AppContainer {
  AppContainer({AppDatabase? database})
    : database = database ?? AppDatabase.instance {
    final serviceRepository = SqfliteServiceRepository(this.database);
    final clientRepository = SqfliteClientRepository(this.database);
    final manicuristRepository = SqfliteManicuristRepository(this.database);
    final appointmentRepository = SqfliteAppointmentRepository(this.database);
    final expenseRepository = SqfliteExpenseRepository(this.database);
    final profileRepository = SqfliteBusinessProfileRepository(this.database);

    catalog = ServiceCatalogService(serviceRepository);
    clients = ClientService(clientRepository, appointmentRepository);
    manicurists = ManicuristService(manicuristRepository);
    schedule = ScheduleService(
      appointmentRepository,
      serviceRepository,
      manicuristRepository,
      clientRepository,
    );
    stats = StatsService(
      appointmentRepository,
      manicuristRepository,
      serviceRepository,
      clientRepository,
    );
    reports = ReportService();
    expenses = ExpenseService(
      expenseRepository,
      const RecurringExpenseSchedule(),
    );
    businessProfile = BusinessProfileService(profileRepository);
    businessFinance = BusinessFinanceService(
      stats,
      expenseRepository,
      const BusinessFinanceCalculator(),
    );
    incomePdf = BusinessIncomePdfService();
    incomeXlsx = BusinessIncomeXlsxService();
    backup = DatabaseBackupService(database: this.database);
    databaseLocation = DatabaseLocationService(database: this.database);
    integrity = DatabaseIntegrityService(this.database);
  }

  static final AppContainer instance = AppContainer();

  final AppDatabase database;
  late final ServiceCatalogService catalog;
  late final ClientService clients;
  late final ManicuristService manicurists;
  late final ScheduleService schedule;
  late final StatsService stats;
  late final ReportService reports;
  late final ExpenseService expenses;
  late final BusinessProfileService businessProfile;
  late final BusinessFinanceService businessFinance;
  late final BusinessIncomePdfService incomePdf;
  late final BusinessIncomeXlsxService incomeXlsx;
  late final DatabaseBackupService backup;
  late final DatabaseLocationService databaseLocation;
  late final DatabaseIntegrityService integrity;

  Future<void> initialize() => database.initialize();
}
