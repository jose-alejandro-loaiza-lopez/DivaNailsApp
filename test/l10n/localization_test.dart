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
  });
}
