import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/widgets/error_retry_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the message and calls retry', (tester) async {
    var retries = 0;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ErrorRetryView(
            message: 'No se pudo cargar',
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    expect(find.text('No se pudo cargar'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(retries, 1);
  });
}
