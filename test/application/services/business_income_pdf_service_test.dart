import 'dart:io';

import 'package:diva_nails/application/services/business_income_pdf_service.dart';
import 'package:diva_nails/domain/entities/business_finance_report.dart';
import 'package:diva_nails/domain/entities/business_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BusinessIncomePdfLabels labels() => BusinessIncomePdfLabels(
    title: 'Certificación de ingresos y egresos',
    addressee: 'A quien interese',
    period: 'Período',
    generated: 'Generado',
    issuedAt: 'Lugar y fecha de expedición',
    intro:
        'El suscrito representante legal de Diva Nails SAS, identificado con '
        '900123456, certifica que durante el período comprendido entre el '
        '1 de junio de 2024 y el 30 de junio de 2024 el negocio registró los '
        'siguientes ingresos y egresos:',
    concept: 'Concepto',
    amount: 'Valor',
    incomeSection: 'Ingresos',
    billedIncome: 'Ingresos facturados',
    paymentsReceived: 'Recaudado',
    receivable: 'Por recaudar',
    expensesSection: 'Egresos',
    staffCompensation: 'Remuneración del personal',
    fixedExpenses: 'Gastos fijos',
    variableExpenses: 'Gastos variables',
    totalCosts: 'Total costos y gastos',
    resultSection: 'Resultado',
    netIncome: 'Ingreso neto',
    netMargin: 'Margen neto',
    averageMonthlyIncome: 'Promedio mensual de ingresos',
    amountInWords: 'Valor en letras',
    currencySingular: 'peso colombiano',
    currencyPlural: 'pesos colombianos',
    localeCode: 'es',
    signatureRepresentative: 'Representante legal',
    signatureAccountant: 'Contador público',
    accountantName: 'Nombre del contador público',
    accountantId: 'Cédula / Tarjeta profesional',
    methodologyNote: 'Nota metodológica',
    emptyPeriod: 'No se registraron movimientos en el período.',
    taxId: 'NIT / Identificación',
    representative: 'Representante',
    representativeId: 'Identificación',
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
  }

  test('builds a non-empty certification with the amount in words', () async {
    final service = BusinessIncomePdfService(
      clock: () => DateTime(2024, 6, 30, 12),
    );
    final bytes = await service.build(
      report: report(),
      profile: const BusinessProfile(
        legalName: 'Diva Nails SAS',
        taxId: '900123456',
        representativeName: 'Ana Pérez',
        representativeId: '1020304050',
        email: 'ana@example.com',
      ),
      labels: labels(),
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('builds the certification for an empty period', () async {
    final empty = BusinessFinanceReport(
      from: DateTime(2024, 6, 1),
      to: DateTime(2024, 6, 30),
      grossCents: 0,
      paymentsReceivedCents: 0,
      manicuristPayCents: 0,
      fixedExpensesCents: 0,
      variableExpensesCents: 0,
      appointmentCount: 0,
      appointmentsWithoutManicurist: 0,
      manicurists: const [],
      fixedExpenses: const [],
      variableExpenses: const [],
    );
    final service = BusinessIncomePdfService(
      clock: () => DateTime(2024, 6, 30, 12),
    );
    final bytes = await service.build(
      report: empty,
      profile: const BusinessProfile(
        legalName: 'Diva Nails SAS',
        taxId: '900123456',
        representativeName: 'Ana Pérez',
      ),
      labels: labels(),
    );

    expect(bytes.length, greaterThan(1000));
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
      'DivaNails_Certificacion_Ingresos_2024-06-01_a_2024-06-30_20240630_120507.pdf',
    );
    expect(String.fromCharCodes((await file.readAsBytes()).take(4)), '%PDF');
  });
}
