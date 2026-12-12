import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/appointments/payment_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rejects negative payments and warns about overpayment', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: PaymentDialog(total: 100, payments: [])),
      ),
    );

    final firstField = find.byType(TextField).first;
    await tester.enterText(firstField, '-10');
    await tester.pump();

    expect(find.text('Los pagos no pueden ser negativos'), findsOneWidget);

    await tester.enterText(firstField, '120');
    await tester.pump();

    expect(find.textContaining('Se guardará como sobrepago'), findsOneWidget);
    expect(find.text('Los pagos no pueden ser negativos'), findsNothing);
  });

  testWidgets('keeps blanks valid', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PaymentDialog(
            total: 0,
            payments: [PaymentEntry(method: 'nequi', amount: 0)],
          ),
        ),
      ),
    );

    expect(find.textContaining('sobrepago'), findsNothing);
    expect(find.text('Los pagos no pueden ser negativos'), findsNothing);
  });
}
