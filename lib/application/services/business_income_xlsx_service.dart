import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../domain/entities/business_finance_report.dart';
import '../../domain/entities/business_profile.dart';
import 'xlsx_writer.dart';

/// Localized labels used by the detailed income/expense workbook.
class BusinessIncomeXlsxLabels {
  const BusinessIncomeXlsxLabels({
    required this.summarySheet,
    required this.incomeSheet,
    required this.expensesSheet,
    required this.staffSheet,
    required this.business,
    required this.taxId,
    required this.representative,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.currency,
    required this.period,
    required this.generated,
    required this.concept,
    required this.amount,
    required this.unitPrice,
    required this.quantity,
    required this.total,
    required this.date,
    required this.client,
    required this.services,
    required this.staff,
    required this.billed,
    required this.collected,
    required this.balance,
    required this.type,
    required this.fixed,
    required this.variable,
    required this.description,
    required this.name,
    required this.percentage,
    required this.compensation,
    required this.billedIncome,
    required this.paymentsReceived,
    required this.receivable,
    required this.staffCompensation,
    required this.fixedExpenses,
    required this.variableExpenses,
    required this.totalCosts,
    required this.netIncome,
    required this.netMargin,
    required this.emptyPeriod,
  });

  final String summarySheet;
  final String incomeSheet;
  final String expensesSheet;
  final String staffSheet;
  final String business;
  final String taxId;
  final String representative;
  final String address;
  final String city;
  final String phone;
  final String email;
  final String currency;
  final String period;
  final String generated;
  final String concept;
  final String amount;
  final String unitPrice;
  final String quantity;
  final String total;
  final String date;
  final String client;
  final String services;
  final String staff;
  final String billed;
  final String collected;
  final String balance;
  final String type;
  final String fixed;
  final String variable;
  final String description;
  final String name;
  final String percentage;
  final String compensation;
  final String billedIncome;
  final String paymentsReceived;
  final String receivable;
  final String staffCompensation;
  final String fixedExpenses;
  final String variableExpenses;
  final String totalCosts;
  final String netIncome;
  final String netMargin;
  final String emptyPeriod;
}

/// Builds a detailed XLSX with summary, income, expenses and staff sheets.
class BusinessIncomeXlsxService {
  BusinessIncomeXlsxService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  Future<Uint8List> build({
    required BusinessFinanceReport report,
    required BusinessProfile profile,
    required BusinessIncomeXlsxLabels labels,
  }) async {
    final workbook = XlsxWorkbook();
    _addSummary(workbook, report, profile, labels);
    _addIncome(workbook, report, labels);
    _addExpenses(workbook, report, labels);
    _addStaff(workbook, report, labels);
    return workbook.build();
  }

  Future<File> export({
    required String directory,
    required BusinessFinanceReport report,
    required BusinessProfile profile,
    required BusinessIncomeXlsxLabels labels,
  }) async {
    final bytes = await build(report: report, profile: profile, labels: labels);
    final dir = Directory(directory);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final now = _clock();
    final timestamp =
        '${now.year}${_two(now.month)}${_two(now.day)}_'
        '${_two(now.hour)}${_two(now.minute)}${_two(now.second)}';
    final file = File(
      p.join(
        dir.path,
        'DivaNails_Ingresos_Gastos_${_isoDate(report.from)}_a_'
        '${_isoDate(report.to)}_$timestamp.xlsx',
      ),
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  void _addSummary(
    XlsxWorkbook workbook,
    BusinessFinanceReport report,
    BusinessProfile profile,
    BusinessIncomeXlsxLabels labels,
  ) {
    final sheet = workbook.addSheet(labels.summarySheet)
      ..freezeHeader = false
      ..columnWidths.addAll([34, 22]);
    sheet.addRow([XlsxCell.text(profile.legalName, style: XlsxStyle.title)]);
    sheet.addRow([
      XlsxCell.text('${labels.taxId}: ${profile.taxId}'),
      XlsxCell.text(
        '${labels.period}: ${_isoDate(report.from)} - ${_isoDate(report.to)}'
        '${profile.currencyCode.isEmpty ? '' : ' · ${labels.currency}: ${profile.currencyCode}'}',
      ),
    ]);
    if (profile.representativeName.isNotEmpty) {
      sheet.addRow([
        XlsxCell.text(
          '${labels.representative}: ${profile.representativeName}',
        ),
        XlsxCell.text('${labels.generated}: ${_dateTime(_clock())}'),
      ]);
    } else {
      sheet.addRow([
        XlsxCell.text(''),
        XlsxCell.text('${labels.generated}: ${_dateTime(_clock())}'),
      ]);
    }
    if (profile.address.isNotEmpty || profile.city.isNotEmpty) {
      sheet.addRow([
        XlsxCell.text(
          '${labels.address}: ${profile.address}'
          '${profile.city.isEmpty ? '' : ' · ${labels.city}: ${profile.city}'}',
        ),
      ]);
    }
    if (profile.phone.isNotEmpty || profile.email.isNotEmpty) {
      sheet.addRow([
        XlsxCell.text(
          [
            if (profile.phone.isNotEmpty) '${labels.phone}: ${profile.phone}',
            if (profile.email.isNotEmpty) '${labels.email}: ${profile.email}',
          ].join(' · '),
        ),
      ]);
    }
    sheet.addRow([XlsxCell.text('')]);
    sheet.addRow([
      XlsxCell.text(labels.concept, style: XlsxStyle.header),
      XlsxCell.text(labels.amount, style: XlsxStyle.header),
    ]);
    void row(String label, int cents) =>
        sheet.addRow([XlsxCell.text(label), XlsxCell.money(cents / 100)]);
    row(labels.billedIncome, report.grossCents);
    row(labels.paymentsReceived, report.paymentsReceivedCents);
    row(labels.receivable, report.pendingCollectionCents);
    row(labels.staffCompensation, report.manicuristPayCents);
    row(labels.fixedExpenses, report.fixedExpensesCents);
    row(labels.variableExpenses, report.variableExpensesCents);
    row(labels.totalCosts, report.totalCostsAndExpensesMoney.cents);
    sheet.addRow([
      XlsxCell.text(labels.netIncome, style: XlsxStyle.bold),
      XlsxCell.money(report.netIncomeMoney.amount, style: XlsxStyle.moneyBold),
    ]);
    sheet.addRow([
      XlsxCell.text(labels.netMargin),
      report.netMargin == null
          ? XlsxCell.text('-')
          : XlsxCell.percent(report.netMargin! / 100),
    ]);
    if (report.isEmpty) {
      sheet.addRow([XlsxCell.text(labels.emptyPeriod)]);
    }
  }

  void _addIncome(
    XlsxWorkbook workbook,
    BusinessFinanceReport report,
    BusinessIncomeXlsxLabels labels,
  ) {
    final sheet = workbook.addSheet(labels.incomeSheet)
      ..autoFilter = true
      ..columnWidths.addAll([12, 26, 36, 18, 15, 15, 15]);
    sheet.addRow([
      XlsxCell.text(labels.date, style: XlsxStyle.header),
      XlsxCell.text(labels.client, style: XlsxStyle.header),
      XlsxCell.text(labels.services, style: XlsxStyle.header),
      XlsxCell.text(labels.staff, style: XlsxStyle.header),
      XlsxCell.text(labels.billed, style: XlsxStyle.header),
      XlsxCell.text(labels.collected, style: XlsxStyle.header),
      XlsxCell.text(labels.balance, style: XlsxStyle.header),
    ]);
    if (report.incomeLines.isEmpty) {
      sheet.addRow([XlsxCell.text(labels.emptyPeriod)]);
    }
    var billed = 0;
    var collected = 0;
    var balance = 0;
    for (final line in report.incomeLines) {
      billed += line.billedCents;
      collected += line.collectedCents;
      balance += line.pendingCents;
      sheet.addRow([
        XlsxCell.date(line.date),
        XlsxCell.text(line.clientName),
        XlsxCell.text(line.services),
        XlsxCell.text(line.staffName),
        XlsxCell.money(line.billedMoney.amount),
        XlsxCell.money(line.collectedMoney.amount),
        XlsxCell.money(line.pendingMoney.amount),
      ]);
    }
    sheet.addRow([
      XlsxCell.text(labels.total, style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.money(billed / 100, style: XlsxStyle.moneyBold),
      XlsxCell.money(collected / 100, style: XlsxStyle.moneyBold),
      XlsxCell.money(balance / 100, style: XlsxStyle.moneyBold),
    ]);
    sheet.autoFilterLastRow = sheet.rows.length - 1;
  }

  void _addExpenses(
    XlsxWorkbook workbook,
    BusinessFinanceReport report,
    BusinessIncomeXlsxLabels labels,
  ) {
    final sheet = workbook.addSheet(labels.expensesSheet)
      ..autoFilter = true
      ..columnWidths.addAll([12, 12, 28, 42, 16, 10, 16]);
    sheet.addRow([
      XlsxCell.text(labels.date, style: XlsxStyle.header),
      XlsxCell.text(labels.type, style: XlsxStyle.header),
      XlsxCell.text(labels.concept, style: XlsxStyle.header),
      XlsxCell.text(labels.description, style: XlsxStyle.header),
      XlsxCell.text(labels.unitPrice, style: XlsxStyle.header),
      XlsxCell.text(labels.quantity, style: XlsxStyle.header),
      XlsxCell.text(labels.amount, style: XlsxStyle.header),
    ]);
    final rows =
        <_ExpenseRow>[
          for (final line in report.fixedExpenses)
            _ExpenseRow(
              date: line.paidOn,
              type: labels.fixed,
              name: line.name,
              description: line.notes,
              amountCents: line.amountCents,
            ),
          for (final line in report.variableExpenses)
            _ExpenseRow(
              date: line.spentOn,
              type: labels.variable,
              name: line.name,
              description: line.description,
              amountCents: line.amountCents,
              unitPriceCents: line.unitPriceCents,
              quantity: line.quantity,
            ),
        ]..sort((a, b) {
          final byDate = a.date.compareTo(b.date);
          if (byDate != 0) return byDate;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    if (rows.isEmpty) {
      sheet.addRow([XlsxCell.text(labels.emptyPeriod)]);
    }
    var total = 0;
    for (final row in rows) {
      total += row.amountCents;
      sheet.addRow([
        XlsxCell.date(row.date),
        XlsxCell.text(row.type),
        XlsxCell.text(row.name),
        XlsxCell.text(row.description),
        row.unitPriceCents == null
            ? XlsxCell.text('')
            : XlsxCell.money(row.unitPriceCents! / 100),
        row.quantity == null
            ? XlsxCell.text('')
            : XlsxCell.number(row.quantity!.toDouble()),
        XlsxCell.money(row.amountCents / 100),
      ]);
    }
    sheet.addRow([
      XlsxCell.text(labels.total, style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.money(total / 100, style: XlsxStyle.moneyBold),
    ]);
    sheet.autoFilterLastRow = sheet.rows.length - 1;
  }

  void _addStaff(
    XlsxWorkbook workbook,
    BusinessFinanceReport report,
    BusinessIncomeXlsxLabels labels,
  ) {
    final sheet = workbook.addSheet(labels.staffSheet)
      ..autoFilter = true
      ..columnWidths.addAll([30, 16, 12, 18]);
    sheet.addRow([
      XlsxCell.text(labels.name, style: XlsxStyle.header),
      XlsxCell.text(labels.billed, style: XlsxStyle.header),
      XlsxCell.text(labels.percentage, style: XlsxStyle.header),
      XlsxCell.text(labels.compensation, style: XlsxStyle.header),
    ]);
    final lines = [...report.manicurists]
      ..sort((a, b) {
        final byPay = b.payCents.compareTo(a.payCents);
        if (byPay != 0) return byPay;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    if (lines.isEmpty) {
      sheet.addRow([XlsxCell.text(labels.emptyPeriod)]);
    }
    var billed = 0;
    var pay = 0;
    for (final line in lines) {
      billed += line.grossCents;
      pay += line.payCents;
      sheet.addRow([
        XlsxCell.text(line.name),
        XlsxCell.money(line.grossMoney.amount),
        XlsxCell.percent(line.percentage / 100),
        XlsxCell.money(line.payMoney.amount),
      ]);
    }
    sheet.addRow([
      XlsxCell.text(labels.total, style: XlsxStyle.bold),
      XlsxCell.money(billed / 100, style: XlsxStyle.moneyBold),
      XlsxCell.text('', style: XlsxStyle.bold),
      XlsxCell.money(pay / 100, style: XlsxStyle.moneyBold),
    ]);
    sheet.autoFilterLastRow = sheet.rows.length - 1;
  }

  String _isoDate(DateTime value) =>
      '${value.year}-${_two(value.month)}-${_two(value.day)}';

  String _dateTime(DateTime value) =>
      '${_isoDate(value)} ${_two(value.hour)}:${_two(value.minute)}';

  String _two(int value) => value.toString().padLeft(2, '0');
}

class _ExpenseRow {
  const _ExpenseRow({
    required this.date,
    required this.type,
    required this.name,
    required this.description,
    required this.amountCents,
    this.unitPriceCents,
    this.quantity,
  });

  final DateTime date;
  final String type;
  final String name;
  final String description;
  final int amountCents;
  final int? unitPriceCents;
  final int? quantity;
}
