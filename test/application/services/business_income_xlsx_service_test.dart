import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:diva_nails/application/services/business_income_xlsx_service.dart';
import 'package:diva_nails/domain/entities/business_finance_report.dart';
import 'package:diva_nails/domain/entities/business_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BusinessIncomeXlsxLabels labels() => const BusinessIncomeXlsxLabels(
    summarySheet: 'Resumen',
    incomeSheet: 'Ingresos',
    expensesSheet: 'Gastos',
    staffSheet: 'Personal',
    business: 'Negocio',
    taxId: 'NIT',
    representative: 'Representante',
    address: 'Dirección',
    city: 'Ciudad',
    phone: 'Teléfono',
    email: 'Correo',
    currency: 'Moneda',
    period: 'Período',
    generated: 'Generado',
    concept: 'Concepto',
    amount: 'Valor',
    unitPrice: 'Valor unitario',
    quantity: 'Unidades',
    total: 'Total',
    date: 'Fecha',
    client: 'Cliente',
    services: 'Servicios',
    staff: 'Personal',
    billed: 'Facturado',
    collected: 'Recaudado',
    balance: 'Saldo',
    type: 'Tipo',
    fixed: 'Fijo',
    variable: 'Variable',
    description: 'Descripción',
    name: 'Nombre',
    percentage: 'Porcentaje',
    compensation: 'Remuneración',
    billedIncome: 'Ingresos facturados',
    paymentsReceived: 'Recaudado',
    receivable: 'Por recaudar',
    staffCompensation: 'Remuneración del personal',
    fixedExpenses: 'Gastos fijos',
    variableExpenses: 'Gastos variables',
    totalCosts: 'Total costos y gastos',
    netIncome: 'Ingreso neto',
    netMargin: 'Margen neto',
    emptyPeriod: 'Sin movimientos',
  );

  BusinessFinanceReport report() => BusinessFinanceReport(
    from: DateTime(2024, 6, 1),
    to: DateTime(2024, 6, 30),
    grossCents: 29000,
    paymentsReceivedCents: 9000,
    manicuristPayCents: 3600,
    fixedExpensesCents: 5000,
    variableExpensesCents: 2500,
    appointmentCount: 2,
    appointmentsWithoutManicurist: 1,
    manicurists: const [
      ManicuristIncomeLine(
        name: 'Rosa',
        appointments: 1,
        grossCents: 9000,
        percentage: 40,
        payCents: 3600,
      ),
    ],
    fixedExpenses: [
      FixedExpenseReportLine(
        name: 'Arriendo',
        dueDate: DateTime(2024, 6, 1),
        paidOn: DateTime(2024, 6, 2),
        amountCents: 5000,
        notes: 'Local',
      ),
    ],
    variableExpenses: [
      VariableExpenseReportLine(
        name: 'Insumos',
        spentOn: DateTime(2024, 6, 5),
        amountCents: 2500,
        unitPriceCents: 1250,
        quantity: 2,
        description: 'Esmaltes',
      ),
    ],
    incomeLines: [
      IncomeReportLine(
        date: DateTime(2024, 6, 1),
        clientName: 'Ana',
        services: 'Manicure',
        staffName: 'Rosa',
        billedCents: 9000,
        collectedCents: 9000,
      ),
      IncomeReportLine(
        date: DateTime(2024, 6, 2),
        clientName: 'Luz',
        services: 'Pedicure',
        staffName: '',
        billedCents: 20000,
        collectedCents: 0,
      ),
    ],
  );

  String sheetText(Archive archive, int sheet) {
    final file = archive.findFile('xl/worksheets/sheet$sheet.xml');
    expect(file, isNotNull);
    return utf8.decode(file!.content);
  }

  test('builds a four-sheet workbook with sorted detail', () async {
    final service = BusinessIncomeXlsxService(
      clock: () => DateTime(2024, 6, 30, 12),
    );
    final bytes = await service.build(
      report: report(),
      profile: const BusinessProfile(
        legalName: 'Diva Nails SAS',
        taxId: '900123456',
        representativeName: 'Ana Pérez',
      ),
      labels: labels(),
    );
    final archive = ZipDecoder().decodeBytes(bytes);

    expect(archive.findFile('xl/workbook.xml'), isNotNull);
    expect(archive.findFile('xl/styles.xml'), isNotNull);
    expect(archive.findFile('xl/worksheets/sheet4.xml'), isNotNull);

    final summary = sheetText(archive, 1);
    expect(summary, contains('Diva Nails SAS'));
    expect(summary, contains('Ingresos facturados'));
    expect(summary, contains('Remuneración del personal'));

    final income = sheetText(archive, 2);
    expect(income, contains('Ana'));
    expect(income, contains('Manicure'));
    expect(income, contains('Luz'));
    expect(income, contains('Pedicure'));
    expect(income, contains('Facturado'));
    expect(income, contains('<v>90.0</v>'));

    final expenses = sheetText(archive, 3);
    expect(expenses, contains('Arriendo'));
    expect(expenses, contains('Insumos'));
    expect(expenses, contains('Fijo'));
    expect(expenses, contains('Variable'));
    expect(expenses, contains('Local'));
    expect(expenses, contains('Esmaltes'));
    expect(expenses, contains('Valor unitario'));
    expect(expenses, contains('Unidades'));
    expect(expenses, contains('<v>12.5</v>'));
    expect(expenses, contains('<v>2.0</v>'));

    final staff = sheetText(archive, 4);
    expect(staff, contains('Rosa'));
    expect(staff, contains('Remuneración'));
    expect(staff, contains('<v>0.4</v>'));
  });

  test('exports an xlsx file with a safe file name', () async {
    final directory = await Directory.systemTemp.createTemp('diva_xlsx_');
    addTearDown(() async {
      if (await directory.exists()) await directory.delete(recursive: true);
    });
    final service = BusinessIncomeXlsxService(
      clock: () => DateTime(2024, 6, 30, 12, 5, 7),
    );
    final file = await service.export(
      directory: directory.path,
      report: report(),
      profile: const BusinessProfile(
        legalName: 'Diva Nails SAS',
        taxId: '900123456',
        representativeName: 'Ana Pérez',
      ),
      labels: labels(),
    );

    expect(await file.exists(), isTrue);
    expect(
      file.uri.pathSegments.last,
      'DivaNails_Ingresos_Gastos_2024-06-01_a_2024-06-30_20240630_120507.xlsx',
    );
    expect(file.path, endsWith('.xlsx'));
  });
}
