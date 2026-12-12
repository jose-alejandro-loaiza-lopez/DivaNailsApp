import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/widgets/date_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    Intl.defaultLocale = 'es';
  });

  testWidgets('renders the selected date and exposes navigation actions', (
    tester,
  ) async {
    var previous = 0;
    var next = 0;
    var today = 0;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DateNavigationBar(
            selectedDate: DateTime(2024, 6, 1),
            onPreviousDay: () => previous++,
            onNextDay: () => next++,
            onGoToToday: () => today++,
          ),
        ),
      ),
    );

    expect(find.textContaining('1/6/2024'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.tap(find.byIcon(Icons.today));

    expect(previous, 1);
    expect(next, 1);
    expect(today, 1);
  });
}
