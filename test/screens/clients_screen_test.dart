import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/clients_screen.dart';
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
    home: ClientsScreen(container: container, appData: AppData.instance),
  );

  testWidgets('searches and creates clients from the inline row', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.runAsync(() async {
      await container.clients.create(phone: '3001112233', name: 'Rosa');
      await container.clients.create(phone: '3004445566', name: 'Ana');
    });

    await tester.pumpWidget(app());
    await settle(tester);

    expect(
      find.text('Buscar por nombre, apellido o teléfono...'),
      findsOneWidget,
    );
    expect(find.text('Rosa'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'rosa');
    await tester.pumpAndSettle();
    expect(find.text('Rosa'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(tester.getSize(fields.first).height, 48);
    await tester.enterText(fields.at(1), '3009998877');
    await tester.enterText(fields.at(2), 'Luisa');
    await tester.enterText(fields.at(3), 'Gomez');
    await tester.enterText(fields.at(4), 'Cali');
    await tester.tap(find.byIcon(Icons.check_circle));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Luisa'), findsOneWidget);
    final saved = await tester.runAsync(() => container.clients.loadSorted());
    expect(saved, isNotNull);
    expect(saved!.map((item) => item.fullName), contains('Luisa Gomez'));
  });

  testWidgets('deletes a client after confirmation', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1600, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.runAsync(
      () => container.clients.create(phone: '3001112233', name: 'Rosa'),
    );

    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.text('Rosa'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar cliente'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Eliminar'));
    await settle(tester);

    expect(find.text('Rosa'), findsNothing);
    final saved = await tester.runAsync(() => container.clients.loadSorted());
    expect(saved, isEmpty);
  });
}
