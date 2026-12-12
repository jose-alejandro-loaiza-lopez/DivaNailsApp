import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/widgets/error_retry_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('error retry view golden', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
          useMaterial3: true,
        ),
        home: Scaffold(
          body: ErrorRetryView(message: 'No se pudo cargar', onRetry: () {}),
        ),
      ),
    );

    await expectLater(
      find.byType(ErrorRetryView),
      matchesGoldenFile('goldens/error_retry_view.png'),
    );
  });
}
