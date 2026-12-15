import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads Spanish and English labels', () async {
    final es = await AppLocalizations.delegate.load(const Locale('es'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    expect(es.navAppointments, 'Registro');
    expect(en.navAppointments, 'Schedule');
    expect(en.commonRetry, 'Retry');
    expect(en.headerDate, 'Date');
    expect(en.exportedTo('C:/tmp/report.csv'), 'Exported to C:/tmp/report.csv');
    expect(en.clientBirthdayShort('03/05'), 'Birthday: 03/05');
    expect(en.appointmentCount(1), '1 appointment');
    expect(en.appointmentCount(3), '3 appointments');
    expect(es.viewAppointments(1), 'Ver 1 cita');
    expect(es.viewAppointments(2), 'Ver 2 citas');
    expect(en.navExpenses, 'Expenses');
    expect(en.navIncome, 'Income');
    expect(en.incomeNet, 'Net income');
    expect(en.expensesFixedPaid, 'Fixed paid');
    expect(es.expensesTitle, 'Gastos');
    expect(es.incomeNet, 'Ingreso neto');
    expect(es.incomeBilled, 'Ingresos facturados');
    expect(en.incomeBilled, 'Billed income');
    expect(es.incomeStaffCompensation, 'Remuneración del personal');
    expect(en.incomeStaffCompensation, 'Personnel compensation');
    expect(es.incomeReceivable, 'Por recaudar');
    expect(en.incomeReceivable, 'Receivable');
    expect(es.incomeExportXlsx, 'Exportar Excel');
    expect(en.incomeExportXlsx, 'Export Excel');
    expect(es.incomePdfTitle, 'Certificación de ingresos y egresos');
    expect(en.incomePdfTitle, 'Certification of income and expenses');
    expect(es.incomePdfAddressee, 'A quien interese');
    expect(en.incomePdfAddressee, 'To whom it may concern');
    expect(
      en.incomePdfIntro('Diva Nails', '9001', 'January 1', 'June 30'),
      contains('Diva Nails'),
    );
    expect(en.dashboardCollection, 'Collection status');
    expect(es.dashboardIncomeTrend, 'Evolución de ingresos');
    expect(es.settingsNavBottom, 'Inferior');
    expect(en.settingsNavBottom, 'Bottom');
    expect(es.settingsNavSide, 'Lateral');
    expect(en.settingsNavSide, 'Side');
    expect(es.settingsAppearance, 'Apariencia');
    expect(en.settingsAppearance, 'Appearance');
    expect(es.cashSummary, 'Resumen del período');
    expect(en.cashSummary, 'Period summary');
    expect(es.cashAverageTicket, 'Ticket promedio');
    expect(en.cashNet, 'Net');
    expect(es.settingsErrorLog, 'Registro de errores');
    expect(en.settingsOpenLogs, 'Open log');
    expect(es.settingsExportExcel, 'Ubicación para exportar');
    expect(es.hintSearchManicurists, 'Buscar manicuristas...');
    expect(en.emptyManicurists, 'No manicurists');
    expect(es.expensesUnitPrice, 'Valor unitario');
    expect(en.expensesUnitPrice, 'Unit price');
    expect(es.expensesQuantity, 'Unidades');
    expect(en.expensesQuantity, 'Units');
    expect(es.expensesUnitsCount(1), '1 unidad');
    expect(es.expensesUnitsCount(2), '2 unidades');
    expect(en.expensesUnitsCount(1), '1 unit');
    expect(en.expensesUnitsCount(2), '2 units');
  });
}
