import 'dart:io';

import 'package:diva_nails/application/services/business_income_pdf_service.dart';
import 'package:diva_nails/domain/entities/business_finance_report.dart';
import 'package:diva_nails/domain/entities/business_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BusinessIncomePdfLabels labels() => BusinessIncomePdfLabels(
    title: 'Estado de ingresos',
    period: 'Período',
    generated: 'Generado',
    business: 'Negocio',
    concept: 'Concepto',
    amount: 'Valor',
    grossIncome: 'Ingreso bruto',
    paymentsReceived: 'Recaudado',
    manicuristPayments: 'Manicuristas',
    fixedExpenses: 'Fijos',
    variableExpenses: 'Variables',
    totalExpenses: 'Total gastos',
    netIncome: 'Ingreso neto',
    netMargin: 'Margen',
    appointments: 'Citas',
    appointmentsWithoutManicurist: 'Sin manicurista',
    noManicuristNote: 'Nota de manicurista',
    methodologyNote: 'Nota metodológica',
    fixedBreakdown: 'Fijos',
    variableBreakdown: 'Variables',
    manicuristBreakdown: 'Manicuristas',
    date: 'Fecha',
    dueDate: 'Vence',
    paidDate: 'Pagado',
    percentage: '%',
    representativeSignature: 'Firma representante',
    accountantSignature: 'Firma contador',
    taxId: 'NIT',
    representative: 'Representante',
    address: 'Dirección',
    city: 'Ciudad',
    phone: 'Teléfono',
    email: 'Correo',
    page: (current, total) => 'Página $current de $total',
  );

  BusinessFinanceReport report({int fixed = 5000, int variable = 2500}) {
    return BusinessFinanceReport(
      from: DateTime(2024, 6, 1),
      to: DateTime(2024, 6, 30),
      grossCents: 29000,
      paymentsReceivedCents: 9000,
      manicuristPayCents: 3600,
      fixedExpensesCents: fixed,
      variableExpensesCents: variable,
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
          amountCents: fixed,
        ),
      ],
      variableExpenses: [
        VariableExpenseReportLine(
          name: 'Insumos',
          spentOn: DateTime(2024, 6, 5),
          amountCents: variable,
          description: 'Esmaltes',
        ),
      ],
    );
  }

  test('builds a non-empty PDF document', () async {
    final service = BusinessIncomePdfService(
      clock: () => DateTime(2024, 6, 30, 12),
    );
    final bytes = await service.build(
      report: report(),
      profile: const BusinessProfile(
        legalName: 'Diva Nails SAS',
        taxId: '900123456',
        representativeName: 'Ana Pérez',
        email: 'ana@example.com',
      ),
      labels: labels(),
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('builds a multi-page PDF with many expenses', () async {
    final base = report();
    final many = BusinessFinanceReport(
      from: base.from,
      to: base.to,
      grossCents: base.grossCents,
      paymentsReceivedCents: base.paymentsReceivedCents,
      manicuristPayCents: base.manicuristPayCents,
      fixedExpensesCents: base.fixedExpensesCents,
      variableExpensesCents: base.variableExpensesCents,
      appointmentCount: base.appointmentCount,
      appointmentsWithoutManicurist: base.appointmentsWithoutManicurist,
      manicurists: base.manicurists,
      fixedExpenses: base.fixedExpenses,
      variableExpenses: List.generate(
        80,
        (index) => VariableExpenseReportLine(
          name: 'Insumo ${index + 1}',
          spentOn: DateTime(2024, 6, (index % 28) + 1),
          amountCents: 1000 + index,
          description: 'Descripción del insumo ${index + 1}',
        ),
      ),
    );
    final service = BusinessIncomePdfService(
      clock: () => DateTime(2024, 6, 30, 12),
    );
    final bytes = await service.build(
      report: many,
      profile: const BusinessProfile(
        legalName: 'Diva Nails SAS',
        taxId: '900123456',
        representativeName: 'Ana Pérez',
      ),
      labels: labels(),
    );

    expect(bytes.length, greaterThan(5000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('exports a letter-sized PDF with a safe file name', () async {
    final directory = await Directory.systemTemp.createTemp('diva_pdf_');
    addTearDown(() async {
      if (await directory.exists()) await directory.delete(recursive: true);
    });
    final service = BusinessIncomePdfService(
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
      'DivaNails_Ingresos_2024-06-01_a_2024-06-30_20240630_120507.pdf',
    );
    expect(String.fromCharCodes((await file.readAsBytes()).take(4)), '%PDF');
  });
}
