import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/services_screen.dart';
import 'package:diva_nails/services/app_data.dart';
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
    home: ServicesScreen(container: container, appData: AppData.instance),
  );

  testWidgets('searches and creates services from the inline row', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.runAsync(() async {
      await container.catalog.create(name: 'Manicure', priceInput: '35000');
      await container.catalog.create(name: 'Pedicure', priceInput: '45000');
    });

    await tester.pumpWidget(app());
    await settle(tester);

    expect(find.text('Buscar servicios...'), findsOneWidget);
    expect(find.text('Manicure'), findsOneWidget);
    expect(find.text('Pedicure'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'mani');
    await tester.pumpAndSettle();
    expect(find.text('Manicure'), findsOneWidget);
    expect(find.text('Pedicure'), findsNothing);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(tester.getSize(fields.first).height, 48);
    await tester.enterText(fields.at(1), 'Uñas acrílicas');
    await tester.enterText(fields.at(2), '60000');
    await tester.tap(find.byIcon(Icons.check_circle));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Uñas acrílicas'), findsOneWidget);
    final saved = await tester.runAsync(() => container.catalog.loadSorted());
    expect(saved, isNotNull);
    expect(saved!.map((item) => item.name), contains('Uñas acrílicas'));
  });

  testWidgets('deletes a service after confirmation', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.runAsync(
      () => container.catalog.create(name: 'Manicure', priceInput: '35000'),
    );

    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.text('Manicure'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar servicio'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Eliminar'));
    await settle(tester);

    expect(find.text('Manicure'), findsNothing);
    final saved = await tester.runAsync(() => container.catalog.loadSorted());
    expect(saved, isEmpty);
  });
}
