import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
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
