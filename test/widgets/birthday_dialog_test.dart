import 'package:diva_nails/screens/clients/birthday_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rejects impossible birthdays', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: BirthdayDialog(day: 31, month: 2)),
      ),
    );

    expect(find.textContaining('no existe'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Aceptar'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('accepts February 29', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: BirthdayDialog(day: 29, month: 2)),
      ),
    );

    expect(find.textContaining('no existe'), findsNothing);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Aceptar'),
    );
    expect(button.onPressed, isNotNull);
  });
}
