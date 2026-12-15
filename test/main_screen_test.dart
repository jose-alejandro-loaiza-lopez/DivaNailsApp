import 'dart:io';

import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/main.dart';
import 'package:diva_nails/services/app_data.dart';
import 'package:diva_nails/services/navigation_settings_service.dart';
import 'package:diva_nails/services/pin_settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  late AppContainer container;
  late Directory supportDirectory;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await NavigationSettingsService.instance.load();
    await PinSettingsService.instance.load();
    PackageInfo.setMockInitialValues(
      appName: 'Diva Nails',
      packageName: 'diva_nails',
      version: '1.8.0',
      buildNumber: '24',
      buildSignature: '',
    );
    supportDirectory = await Directory.systemTemp.createTemp('diva_main_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async {
            if (call.method == 'getApplicationSupportDirectory') {
              return supportDirectory.path;
            }
            return null;
          },
        );
    container = AppContainer(
      database: AppDatabase(
        factory: databaseFactoryFfi,
        pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
      ),
    );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    if (await supportDirectory.exists()) {
      await supportDirectory.delete(recursive: true);
    }
  });

  Widget app() => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MainScreen(container: container, appData: AppData.instance),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  Finder navIcon(IconData icon) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );

  testWidgets('PIN protects cash, expenses and income tabs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.runAsync(
      () => PinSettingsService.instance.enableWithPin('1234'),
    );

    await tester.pumpWidget(app());
    await settle(tester);
    expect(selectedTab(tester), 0);

    await tester.tap(navIcon(Icons.monetization_on_outlined));
    await settle(tester);
    expect(find.text('Ingresar PIN'), findsOneWidget);
    expect(selectedTab(tester), 0);

    await tester.tap(find.text('Cancelar'));
    await settle(tester);
    expect(find.text('Ingresar PIN'), findsNothing);
    expect(selectedTab(tester), 0);

    await tester.tap(navIcon(Icons.monetization_on_outlined));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '0000',
    );
    await tester.tap(find.text('Aceptar'));
    await settle(tester);
    expect(find.text('PIN incorrecto.'), findsOneWidget);
    expect(selectedTab(tester), 0);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '1234',
    );
    await tester.tap(find.text('Aceptar'));
    await settle(tester);
    expect(find.text('Ingresar PIN'), findsNothing);
    expect(selectedTab(tester), 4);

    await tester.tap(navIcon(Icons.settings_outlined));
    await settle(tester);
    expect(selectedTab(tester), 7);

    // The unlock lasts for the rest of the session.
    AppData.instance.requestTab(5);
    await settle(tester);
    expect(find.text('Ingresar PIN'), findsNothing);
    expect(selectedTab(tester), 5);

    // A new app session asks for the PIN again.
    await tester.runAsync(() => PinSettingsService.instance.load());
    await settle(tester);
    AppData.instance.requestTab(6);
    await settle(tester);
    expect(find.text('Ingresar PIN'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);
    expect(selectedTab(tester), 5);
  });

  testWidgets('unprotected tabs open without asking for the PIN', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.runAsync(
      () => PinSettingsService.instance.enableWithPin('1234'),
    );

    await tester.pumpWidget(app());
    await settle(tester);

    await tester.tap(navIcon(Icons.receipt_long_outlined));
    await settle(tester);
    expect(find.text('Ingresar PIN'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);
    expect(selectedTab(tester), 0);

    await tester.tap(navIcon(Icons.person_outline));
    await settle(tester);
    expect(find.text('Ingresar PIN'), findsNothing);
    expect(selectedTab(tester), 1);
  });
}
