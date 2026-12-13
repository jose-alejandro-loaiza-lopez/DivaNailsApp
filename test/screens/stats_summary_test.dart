import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/services/stats_calculator.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/stats/stats_summary.dart';
import 'package:diva_nails/widgets/dashboard/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PeriodStats stats() => calculatePeriodStats(
    appointments: [
      Appointment(
        serviceEntries: const [],
        date: DateTime(2024, 6, 1),
        totalPrice: 100,
        adicional: 20,
        manicuristId: 1,
        payments: [
          PaymentEntry(method: 'nequi', amount: 60),
          PaymentEntry(method: 'efectivo', amount: 20),
        ],
      ),
      Appointment(
        serviceEntries: const [],
        date: DateTime(2024, 6, 2),
        totalPrice: 80,
        manicuristId: 2,
        payments: [PaymentEntry(method: 'efectivo', amount: 40)],
      ),
    ],
    manicurists: [
      Manicurist(id: 1, name: 'Rosa', profitPercentage: 40),
      Manicurist(id: 2, name: 'Ana', profitPercentage: 30),
    ],
  );

  Widget app({required VoidCallback onExport}) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
      useMaterial3: true,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: StatsSummary(stats: stats(), onExport: onExport),
      ),
    ),
  );

  testWidgets('renders the renewed cash dashboard', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var exported = false;

    await tester.pumpWidget(app(onExport: () => exported = true));
    await tester.pumpAndSettle();

    expect(find.text('Resumen del período'), findsOneWidget);
    expect(find.byType(DashboardDonutBlock), findsOneWidget);
    expect(find.text('Detalle por manicurista'), findsOneWidget);
    expect(find.text('Rosa'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Medios de pago'), findsOneWidget);
    expect(find.text('Ticket promedio'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final exportButton = find.widgetWithText(FilledButton, 'Exportar a Excel');
    await tester.ensureVisible(exportButton);
    await tester.tap(exportButton);
    expect(exported, isTrue);
  });

  testWidgets('cash dashboard stays usable at a narrow width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(760, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app(onExport: () {}));
    await tester.pumpAndSettle();

    expect(find.text('Resumen del período'), findsOneWidget);
    expect(find.text('Rosa'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
