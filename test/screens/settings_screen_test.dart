import 'dart:io';

import 'package:diva_nails/application/app_container.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/settings_screen.dart';
import 'package:diva_nails/services/app_data.dart';
import 'package:diva_nails/services/export_settings_service.dart';
import 'package:diva_nails/services/locale_service.dart';
import 'package:diva_nails/services/navigation_settings_service.dart';
import 'package:diva_nails/services/pin_settings_service.dart';
import 'package:diva_nails/services/theme_service.dart';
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
    await ExportSettingsService.instance.load();
    await ThemeService.instance.load();
    await LocaleService.instance.load();
    await PinSettingsService.instance.load();
    PackageInfo.setMockInitialValues(
      appName: 'Diva Nails',
      packageName: 'diva_nails',
      version: '1.7.1',
      buildNumber: '22',
      buildSignature: '',
    );
    supportDirectory = await Directory.systemTemp.createTemp('diva_settings_');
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
    home: SettingsScreen(container: container, appData: AppData.instance),
  );

  testWidgets('settings is organized in sections and changes navigation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Apariencia'), findsOneWidget);
    expect(find.text('Datos y almacenamiento'), findsOneWidget);
    expect(find.text('Mantenimiento'), findsOneWidget);
    expect(find.text('Información'), findsWidgets);
    expect(find.text('Posición de la navegación'), findsOneWidget);
    expect(find.text('Inferior'), findsOneWidget);
    expect(find.text('Lateral'), findsOneWidget);
    expect(find.text('Registro de errores'), findsOneWidget);
    expect(find.text('Ubicación para exportar'), findsOneWidget);

    await tester.tap(find.text('Lateral'));
    await tester.pumpAndSettle();
    expect(
      NavigationSettingsService.instance.position,
      NavigationPosition.side,
    );

    await tester.tap(find.text('Inferior'));
    await tester.pumpAndSettle();
    expect(
      NavigationSettingsService.instance.position,
      NavigationPosition.bottom,
    );
  });

  testWidgets('changes appearance and runs the integrity diagnostics', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final darkMode = ThemeService.instance.darkMode;
    final darkSwitch = find.descendant(
      of: find.widgetWithText(SwitchListTile, 'Modo oscuro'),
      matching: find.byType(Switch),
    );
    await tester.tap(darkSwitch);
    await tester.pumpAndSettle();
    expect(ThemeService.instance.darkMode, !darkMode);
    await tester.tap(darkSwitch);
    await tester.pumpAndSettle();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(LocaleService.instance.locale.languageCode, 'en');
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    expect(LocaleService.instance.locale.languageCode, 'es');

    await tester.tap(find.widgetWithText(OutlinedButton, 'Verificar'));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Diagnóstico de la base de datos'), findsWidgets);
    expect(find.text('integrity_check: ok'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
  });

  testWidgets('enables, changes and removes PIN protection', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Seguridad'), findsOneWidget);
    expect(
      find.text('Proteger Caja, Gastos e Ingresos con PIN'),
      findsOneWidget,
    );

    final pinSwitch = find.descendant(
      of: find.widgetWithText(
        SwitchListTile,
        'Proteger Caja, Gastos e Ingresos con PIN',
      ),
      matching: find.byType(Switch),
    );
    await tester.ensureVisible(pinSwitch);
    await tester.tap(pinSwitch);
    await tester.pumpAndSettle();

    Finder dialogFields() => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );

    expect(find.text('Configurar PIN'), findsOneWidget);
    await tester.enterText(dialogFields().at(0), '1234');
    await tester.enterText(dialogFields().at(1), '1234');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();

    expect(PinSettingsService.instance.enabled, isTrue);
    expect(PinSettingsService.instance.verifyPin('1234'), isTrue);
    expect(find.text('Cambiar PIN'), findsOneWidget);

    await tester.ensureVisible(find.text('Cambiar PIN'));
    await tester.tap(find.text('Cambiar PIN'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(dialogFields().at(0), '0000');
    await tester.enterText(dialogFields().at(1), '5678');
    await tester.enterText(dialogFields().at(2), '5678');
    await tester.tap(find.text('Aceptar'));
    await tester.pump();
    expect(find.text('PIN incorrecto.'), findsOneWidget);

    await tester.enterText(dialogFields().at(0), '1234');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(PinSettingsService.instance.verifyPin('5678'), isTrue);

    await tester.ensureVisible(pinSwitch);
    await tester.tap(pinSwitch);
    await tester.pumpAndSettle();
    expect(find.text('Desactivar PIN'), findsOneWidget);
    await tester.enterText(dialogFields().first, '5678');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();

    expect(PinSettingsService.instance.enabled, isFalse);
    expect(find.text('Cambiar PIN'), findsNothing);
  });

  testWidgets('settings stays usable at a narrow width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Apariencia'), findsOneWidget);
    expect(find.text('Información'), findsWidgets);
  });
}
