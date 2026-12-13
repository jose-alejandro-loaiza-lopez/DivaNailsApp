import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/stats_screen.dart';
import 'package:diva_nails/services/app_data.dart';
import 'package:diva_nails/services/time_config.dart';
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
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    container = AppContainer(database: database);
  });

  tearDown(() => database.close());

  Future<void> seed(WidgetTester tester) async {
    await tester.runAsync(() async {
      await container.manicurists.save(name: 'Rosa', profitInput: '40');
      final manicurist = (await container.manicurists.load()).single;
      await container.schedule.save(
        Appointment(
          serviceEntries: [
            ServiceEntry(serviceId: 1, name: 'Manicure', price: 100),
          ],
          manicuristId: manicurist.id,
          manicuristName: manicurist.name,
          date: TimeConfig.today(),
          totalPrice: 100,
          payments: [PaymentEntry(method: 'efectivo', amount: 100)],
          time: '10:00',
        ),
      );
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  Widget app() => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: StatsScreen(container: container, appData: AppData.instance),
  );

  testWidgets('cash screen renders its renewed dashboard and date modes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await seed(tester);

    await tester.pumpWidget(app());
    await settle(tester);

    expect(find.text('Caja'), findsOneWidget);
    expect(find.text('Resumen del período'), findsOneWidget);
    expect(find.text('Detalle por manicurista'), findsOneWidget);
    expect(find.text('Rosa'), findsOneWidget);
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.actions, isNull);
    expect(
      find.ancestor(
        of: find.text('Semana').first,
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Rango'));
    await settle(tester);
    expect(find.text('Desde'), findsOneWidget);
    expect(find.text('Hasta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigates weeks and opens the week picker', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await seed(tester);

    String weekLabel() => tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .firstWhere((text) => text.startsWith('Semana '));

    await tester.pumpWidget(app());
    await settle(tester);
    final initial = weekLabel();

    await tester.tap(find.byTooltip('Semana anterior'));
    await settle(tester);
    expect(weekLabel(), isNot(initial));

    await tester.tap(find.byTooltip('Semana siguiente'));
    await settle(tester);
    expect(weekLabel(), initial);

    await tester.tap(find.text(initial).first);
    await tester.pumpAndSettle();
    expect(find.text('Seleccionar semana'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ir al período actual'));
    await settle(tester);
    expect(weekLabel(), initial);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cash controls stay usable at a narrow width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(760, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await seed(tester);

    await tester.pumpWidget(app());
    await settle(tester);

    expect(find.text('Semana'), findsWidgets);
    expect(find.text('Rango'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
