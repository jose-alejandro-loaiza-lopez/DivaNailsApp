import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/appointments/appointment_controllers.dart';
import 'package:diva_nails/screens/appointments/appointment_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('appointment row exposes create/edit interactions', (
    tester,
  ) async {
    final controllers = AptRowControllers()
      ..clientName = 'Ana'
      ..clientPhone = '300'
      ..time24 = '09:00'
      ..adicional = 5;
    controllers.updateServices([
      ServiceEntry(serviceId: 1, name: 'Manicure', price: 50),
    ], const []);
    final notifiers = List.generate(9, (_) => ValueNotifier<double>(40));
    addTearDown(() {
      controllers.dispose();
      for (final notifier in notifiers) {
        notifier.dispose();
      }
    });

    var clientTaps = 0;
    var timeTaps = 0;
    var saves = 0;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            height: 48,
            child: AppointmentRow(
              controllers: controllers,
              isNewRow: false,
              even: false,
              readOnly: false,
              hasPaymentError: false,
              horaW: notifiers[0],
              clienteW: notifiers[1],
              telW: notifiers[2],
              serviciosW: notifiers[3],
              manW: notifiers[4],
              descW: notifiers[5],
              adicW: notifiers[6],
              pagoW: notifiers[7],
              totalW: notifiers[8],
              onTapClient: () => clientTaps++,
              onTapServices: () {},
              onTapManicurist: () {},
              onTapPayment: () {},
              onTapTime: () => timeTaps++,
              onSave: () async => saves++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ana'));
    await tester.tap(find.text('9:00 AM'));
    expect(clientTaps, 1);
    expect(timeTaps, 1);
    expect(controllers.servicesText, contains('Manicure'));
  });
}
