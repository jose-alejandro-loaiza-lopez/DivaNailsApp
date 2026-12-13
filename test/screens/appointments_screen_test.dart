import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/appointments/appointments_screen.dart';
import 'package:diva_nails/services/app_data.dart';
import 'package:diva_nails/services/time_config.dart';
import 'package:diva_nails/services/unsaved_changes_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late AppContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    UnsavedChangesGuard.instance.clear();
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    container = AppContainer(database: database);
  });

  tearDown(() async {
    UnsavedChangesGuard.instance.clear();
    await database.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Widget app() => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: AppointmentsScreen(container: container, appData: AppData.instance),
  );

  testWidgets('selects services and a manicurist for a new appointment', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await container.catalog.create(name: 'Manicure', priceInput: '35000');
      await container.manicurists.save(name: 'Rosa', profitInput: '40');
    });
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);

    await tester.tap(find.text('Toca para seleccionar...').at(1));
    await settle(tester);
    expect(find.text('Seleccionar servicios'), findsOneWidget);
    await tester.tap(find.text('Manicure'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aceptar'));
    await settle(tester);
    expect(find.textContaining('Manicure'), findsWidgets);

    await tester.tap(find.text('Toca para asignar...').first);
    await settle(tester);
    expect(find.text('Seleccionar manicurista'), findsOneWidget);
    await tester.tap(find.text('Rosa'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aceptar'));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Rosa'), findsOneWidget);
    final day = await tester.runAsync(
      () => container.schedule.loadDay(TimeConfig.today()),
    );
    expect(day!.appointments, hasLength(1));
    expect(day.appointments.single.serviceEntries.single.name, 'Manicure');
    expect(day.appointments.single.manicuristId, isNotNull);
  });

  testWidgets('deletes an existing appointment after confirmation', (
    tester,
  ) async {
    await tester.runAsync(
      () => container.schedule.save(
        Appointment(
          clientName: 'Cliente Uno',
          serviceEntries: const [],
          date: TimeConfig.today(),
          totalPrice: 0,
          time: '10:00',
        ),
      ),
    );
    await tester.binding.setSurfaceSize(const Size(2000, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.text('Cliente Uno'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar registro'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Eliminar'));
    await settle(tester);

    expect(find.text('Cliente Uno'), findsNothing);
    final day = await tester.runAsync(
      () => container.schedule.loadDay(TimeConfig.today()),
    );
    expect(day!.appointments, isEmpty);
  });

  testWidgets('navigates between days and returns to today', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.textContaining('Hoy'), findsWidgets);

    await tester.tap(find.byIcon(Icons.skip_previous));
    await settle(tester);
    expect(find.textContaining('Hace 21 días'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await settle(tester);
    expect(find.textContaining('Hace 22 días'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.today));
    await settle(tester);
    expect(find.textContaining('Hoy'), findsWidgets);
  });

  testWidgets(
    'selecting a client on a day without records saves and shows the name',
    (tester) async {
      await tester.runAsync(
        () => container.clients.create(
          phone: '3001234567',
          name: 'Ana',
          lastName: 'Perez',
        ),
      );
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(app());
      await settle(tester);

      expect(find.text('Toca para seleccionar...'), findsWidgets);
      await tester.tap(find.text('Toca para seleccionar...').first);
      await settle(tester);
      expect(find.text('Seleccionar cliente'), findsOneWidget);

      await tester.tap(find.text('Ana Perez'));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Ana Perez'), findsOneWidget);

      final day = await tester.runAsync(
        () => container.schedule.loadDay(TimeConfig.today()),
      );
      expect(day, isNotNull);
      expect(day!.appointments, hasLength(1));
      expect(day.appointments.single.clientId, isNotNull);
      expect(UnsavedChangesGuard.instance.hasUnsavedChanges, isFalse);
    },
  );
}
