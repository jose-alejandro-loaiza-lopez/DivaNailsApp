import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/service.dart';
import 'package:diva_nails/domain/services/iso_week.dart';
import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:diva_nails/screens/appointments/manicurist_selection_dialog.dart';
import 'package:diva_nails/screens/appointments/services_selection_dialog.dart';
import 'package:diva_nails/screens/clients/client_appointments_dialog.dart';
import 'package:diva_nails/screens/stats/week_picker_dialog.dart';
import 'package:diva_nails/services/app_data.dart';
import 'package:diva_nails/services/time_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget home) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  testWidgets('week picker changes year and returns the selected week', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    IsoWeek? result;

    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showWeekPickerDialog(
                    context: context,
                    year: 2024,
                    week: 10,
                    today: DateTime(2024, 3, 6),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Seleccionar semana'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsOneWidget);

    await tester.tap(find.text('Sem 5').first);
    await tester.pumpAndSettle();

    expect(result?.week, 5);
    expect(result?.year, 2025);
  });

  testWidgets('service selection filters, toggles and returns ids', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    List<int>? result;

    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showDialog<List<int>>(
                    context: context,
                    builder: (ctx) => ServicesSelectionDialog(
                      services: [
                        Service(id: 1, name: 'Manicure', price: 35000),
                        Service(id: 2, name: 'Pedicure', price: 45000),
                      ],
                      selectedIds: const [1],
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Seleccionar servicios'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'pedi');
    await tester.pumpAndSettle();
    expect(find.text('Pedicure'), findsOneWidget);
    expect(find.text('Manicure'), findsNothing);

    await tester.tap(find.text('Pedicure'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aceptar'));
    await tester.pumpAndSettle();

    expect(result, containsAll(<int>[1, 2]));
  });

  testWidgets('manicurist selection returns the chosen id or cancel', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    int? result;

    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showDialog<int>(
                    context: context,
                    builder: (ctx) => ManicuristSelectionDialog(
                      manicurists: [
                        Manicurist(id: 1, name: 'Rosa', profitPercentage: 40),
                        Manicurist(id: 2, name: 'Ana', profitPercentage: 30),
                      ],
                      selectedId: 1,
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Seleccionar manicurista'), findsOneWidget);
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aceptar'));
    await tester.pumpAndSettle();
    expect(result, 2);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(result, -1);
  });

  testWidgets('client appointments dialog handles empty and existing history', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final client = Client(id: 1, name: 'Ana', lastName: 'Perez');
    final today = TimeConfig.today();
    final appointments = [
      Appointment(
        serviceEntries: [
          ServiceEntry(serviceId: 1, name: 'Manicure', price: 35000),
        ],
        date: today,
        totalPrice: 35000,
      ),
      Appointment(
        serviceEntries: const [],
        date: today.subtract(const Duration(days: 1)),
        totalPrice: 0,
      ),
      Appointment(
        serviceEntries: const [],
        date: today.subtract(const Duration(days: 3)),
        totalPrice: 0,
      ),
    ];

    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => ClientAppointmentsDialog(
                        client: client,
                        appointments: const [],
                      ),
                    ),
                    child: const Text('empty'),
                  ),
                  ElevatedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => ClientAppointmentsDialog(
                        client: client,
                        appointments: appointments,
                      ),
                    ),
                    child: const Text('history'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('empty'));
    await tester.pumpAndSettle();
    expect(find.text('Sin citas registradas'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('history'));
    await tester.pumpAndSettle();
    expect(find.text('Citas de Ana Perez'), findsOneWidget);
    expect(find.text('Hoy'), findsOneWidget);
    expect(find.text('Ayer'), findsOneWidget);
    expect(find.text('Hace 3 días'), findsOneWidget);
    expect(find.text('Manicure'), findsOneWidget);
    expect(find.text('Sin servicios'), findsNWidgets(2));

    await tester.tap(find.text('Hace 3 días'));
    await tester.pumpAndSettle();
    expect(
      AppData.instance.navigateToDate,
      today.subtract(const Duration(days: 3)),
    );
    AppData.instance.consumeNavigateToDate();
  });
}
