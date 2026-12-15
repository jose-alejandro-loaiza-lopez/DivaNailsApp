import 'dart:async';

import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/services/pin_settings_service.dart';
import 'package:diva_nails/widgets/pin_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final service = PinSettingsService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await service.load();
  });

  Future<BuildContext> host(WidgetTester tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            captured = context;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    return captured;
  }

  Finder dialogFields() => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(TextField),
  );

  testWidgets('set PIN dialog validates length and confirmation', (
    tester,
  ) async {
    final context = await host(tester);
    bool? result;
    unawaited(
      showSetPinDialog(
        context,
        service: service,
        title: 'Configurar PIN',
        message: 'Elige un PIN de 4 a 6 dígitos.',
      ).then((value) => result = value),
    );
    await tester.pumpAndSettle();

    expect(find.text('Configurar PIN'), findsOneWidget);
    expect(tester.widget<TextField>(dialogFields().at(0)).obscureText, isTrue);
    expect(find.byTooltip('Mostrar PIN'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Mostrar PIN').first);
    await tester.pump();
    expect(tester.widget<TextField>(dialogFields().at(0)).obscureText, isFalse);
    expect(find.byTooltip('Ocultar PIN'), findsOneWidget);

    await tester.tap(find.byTooltip('Ocultar PIN'));
    await tester.pump();
    expect(tester.widget<TextField>(dialogFields().at(0)).obscureText, isTrue);

    await tester.enterText(dialogFields().at(0), '123');
    await tester.enterText(dialogFields().at(1), '123');
    await tester.tap(find.text('Aceptar'));
    await tester.pump();
    expect(find.text('El PIN debe tener entre 4 y 6 dígitos.'), findsOneWidget);
    expect(service.enabled, isFalse);

    await tester.enterText(dialogFields().at(0), '1234');
    await tester.enterText(dialogFields().at(1), '9999');
    await tester.tap(find.text('Aceptar'));
    await tester.pump();
    expect(find.text('Los PIN no coinciden.'), findsOneWidget);
    expect(service.enabled, isFalse);

    await tester.enterText(dialogFields().at(1), '1234');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(service.enabled, isTrue);
    expect(service.verifyPin('1234'), isTrue);
  });

  testWidgets(
    'verification dialog rejects wrong PIN and accepts the right one',
    (tester) async {
      await service.enableWithPin('4321');
      final context = await host(tester);
      bool? result;
      unawaited(
        showPinVerificationDialog(
          context,
          service: service,
          title: 'Ingresar PIN',
          message: 'Ingresa tu PIN para acceder a esta sección.',
        ).then((value) => result = value),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Mostrar PIN'), findsNothing);
      expect(
        tester.widget<TextField>(dialogFields().first).obscureText,
        isTrue,
      );

      await tester.enterText(dialogFields().first, '0000');
      await tester.tap(find.text('Aceptar'));
      await tester.pump();
      expect(find.text('PIN incorrecto.'), findsOneWidget);
      expect(result, isNull);

      await tester.enterText(dialogFields().first, '4321');
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets('change PIN dialog verifies the current PIN', (tester) async {
    await service.enableWithPin('1111');
    final context = await host(tester);
    bool? result;
    unawaited(
      showSetPinDialog(
        context,
        service: service,
        title: 'Cambiar PIN',
        message: 'Ingresa tu PIN actual y el nuevo PIN.',
        requireCurrent: true,
      ).then((value) => result = value),
    );
    await tester.pumpAndSettle();

    expect(dialogFields(), findsNWidgets(3));
    expect(find.byTooltip('Mostrar PIN'), findsNWidgets(3));

    await tester.enterText(dialogFields().at(0), '0000');
    await tester.enterText(dialogFields().at(1), '2222');
    await tester.enterText(dialogFields().at(2), '2222');
    await tester.tap(find.text('Aceptar'));
    await tester.pump();
    expect(find.text('PIN incorrecto.'), findsOneWidget);
    expect(service.verifyPin('1111'), isTrue);

    await tester.enterText(dialogFields().at(0), '1111');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(service.verifyPin('1111'), isFalse);
    expect(service.verifyPin('2222'), isTrue);
  });
}
