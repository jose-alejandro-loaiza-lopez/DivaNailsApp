import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/business_finance_report.dart';
import '../../domain/entities/business_profile.dart';
import '../../utils/formatters.dart';

/// Localized labels used by the formal business income PDF.
class BusinessIncomePdfLabels {
  const BusinessIncomePdfLabels({
    required this.title,
    required this.period,
    required this.generated,
    required this.business,
    required this.concept,
    required this.amount,
    required this.grossIncome,
    required this.paymentsReceived,
    required this.manicuristPayments,
    required this.fixedExpenses,
    required this.variableExpenses,
    required this.totalExpenses,
    required this.netIncome,
    required this.netMargin,
    required this.appointments,
    required this.appointmentsWithoutManicurist,
    required this.noManicuristNote,
    required this.methodologyNote,
    required this.fixedBreakdown,
    required this.variableBreakdown,
    required this.manicuristBreakdown,
    required this.date,
    required this.dueDate,
    required this.paidDate,
    required this.percentage,
    required this.representativeSignature,
    required this.accountantSignature,
    required this.taxId,
    required this.representative,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.page,
  });

  final String title;
  final String period;
  final String generated;
  final String business;
  final String concept;
  final String amount;
  final String grossIncome;
  final String paymentsReceived;
  final String manicuristPayments;
  final String fixedExpenses;
  final String variableExpenses;
  final String totalExpenses;
  final String netIncome;
  final String netMargin;
  final String appointments;
  final String appointmentsWithoutManicurist;
  final String noManicuristNote;
  final String methodologyNote;
  final String fixedBreakdown;
  final String variableBreakdown;
  final String manicuristBreakdown;
  final String date;
  final String dueDate;
  final String paidDate;
  final String percentage;
  final String representativeSignature;
  final String accountantSignature;
  final String taxId;
  final String representative;
  final String address;
  final String city;
  final String phone;
  final String email;

  /// Receives the current and total page count.
  final String Function(int current, int total) page;
}

/// Builds and writes the formal income report. Widgets are responsible for
/// validating the business profile before calling this service.
class BusinessIncomePdfService {
  BusinessIncomePdfService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  Future<Uint8List> build({
    required BusinessFinanceReport report,
    required BusinessProfile profile,
    required BusinessIncomePdfLabels labels,
  }) async {
    final document = pw.Document(title: labels.title);
    final generatedAt = _clock();
    final regular = pw.Font.ttf(
      await rootBundle.load('Assets/fonts/roboto-regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('Assets/fonts/roboto-bold.ttf'),
    );
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final currency = profile.currencyCode.trim().isEmpty
        ? 'COP'
        : profile.currencyCode.trim().toUpperCase();
    final symbol = switch (currency) {
      'COP' || 'USD' || 'MXN' || 'ARS' || 'CLP' || 'DOP' => '\$',
      'EUR' => '€',
      'GBP' => '£',
      _ => '$currency ',
    };
    String money(double value) => '$symbol ${formatPriceWithDots(value)}';

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        maxPages: 100,
        theme: theme,
        margin: const pw.EdgeInsets.fromLTRB(42, 40, 42, 42),
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '${labels.generated}: ${_dateTime(generatedAt)}',
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey700,
                ),
              ),
              pw.Text(
                labels.page(context.pageNumber, context.pagesCount),
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
        ),
        build: (context) => [
          _businessHeader(profile, labels),
          pw.SizedBox(height: 14),
          pw.Text(
            labels.title,
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey900,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '${labels.period}: ${_date(report.from)} - ${_date(report.to)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            '${labels.generated}: ${_dateTime(generatedAt)}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          _summaryTable(report, labels, money),
          pw.SizedBox(height: 14),
          _manicuristTable(report, labels, money),
          pw.SizedBox(height: 14),
          ..._fixedTables(report, labels, money),
          pw.SizedBox(height: 14),
          ..._variableTables(report, labels, money),
          pw.SizedBox(height: 14),
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
            ),
            child: pw.Text(
              labels.methodologyNote,
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
            ),
          ),
          if (report.hasAppointmentsWithoutManicurist) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              labels.noManicuristNote,
              style: const pw.TextStyle(
                fontSize: 8,
                color: PdfColors.orange800,
              ),
            ),
          ],
          pw.SizedBox(height: 36),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _signature(labels.representativeSignature),
              _signature(labels.accountantSignature),
            ],
          ),
        ],
      ),
    );
    return document.save();
  }

  Future<File> export({
    required String directory,
    required BusinessFinanceReport report,
    required BusinessProfile profile,
    required BusinessIncomePdfLabels labels,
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
        'DivaNails_Ingresos_${_isoDate(report.from)}_a_'
        '${_isoDate(report.to)}_$timestamp.pdf',
      ),
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  pw.Widget _businessHeader(
    BusinessProfile profile,
    BusinessIncomePdfLabels labels,
  ) {
    final lines = <String>[
      if (profile.taxId.isNotEmpty) '${labels.taxId}: ${profile.taxId}',
      if (profile.representativeName.isNotEmpty)
        '${labels.representative}: ${profile.representativeName}',
      if (profile.address.isNotEmpty) '${labels.address}: ${profile.address}',
      if (profile.city.isNotEmpty) '${labels.city}: ${profile.city}',
      if (profile.phone.isNotEmpty) '${labels.phone}: ${profile.phone}',
      if (profile.email.isNotEmpty) '${labels.email}: ${profile.email}',
    ];
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.blueGrey50,
        border: pw.Border.all(color: PdfColors.blueGrey200, width: 0.8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            profile.legalName,
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey900,
            ),
          ),
          for (final line in lines)
            pw.Text(line, style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  pw.Widget _summaryTable(
    BusinessFinanceReport report,
    BusinessIncomePdfLabels labels,
    String Function(double) money,
  ) {
    final rows = <List<String>>[
      [labels.grossIncome, money(report.grossMoney.amount)],
      [labels.paymentsReceived, money(report.paymentsReceivedMoney.amount)],
      [labels.manicuristPayments, money(report.manicuristPayMoney.amount)],
      [labels.fixedExpenses, money(report.fixedExpensesMoney.amount)],
      [labels.variableExpenses, money(report.variableExpensesMoney.amount)],
      [labels.totalExpenses, money(report.totalExpensesMoney.amount)],
      [labels.netIncome, money(report.netIncomeMoney.amount)],
      [
        labels.netMargin,
        report.netMargin == null
            ? '-'
            : '${report.netMargin!.toStringAsFixed(2)}%',
      ],
      [labels.appointments, '${report.appointmentCount}'],
      [
        labels.appointmentsWithoutManicurist,
        '${report.appointmentsWithoutManicurist}',
      ],
    ];
    return pw.TableHelper.fromTextArray(
      headers: [labels.concept, labels.amount],
      data: rows,
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontSize: 9,
        fontWeight: pw.FontWeight.bold,
      ),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(2),
      },
    );
  }

  pw.Widget _manicuristTable(
    BusinessFinanceReport report,
    BusinessIncomePdfLabels labels,
    String Function(double) money,
  ) {
    if (report.manicurists.isEmpty) {
      return _emptySection(labels.manicuristBreakdown);
    }
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle(labels.manicuristBreakdown),
        pw.TableHelper.fromTextArray(
          headers: [
            labels.concept,
            labels.appointments,
            labels.percentage,
            labels.amount,
          ],
          data: [
            for (final line in report.manicurists)
              [
                line.name,
                '${line.appointments}',
                '${formatPrice(line.percentage)}%',
                money(line.payMoney.amount),
              ],
          ],
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          headerStyle: pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
          ),
          cellStyle: const pw.TextStyle(fontSize: 8),
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 2,
          ),
        ),
      ],
    );
  }

  List<pw.Widget> _fixedTables(
    BusinessFinanceReport report,
    BusinessIncomePdfLabels labels,
    String Function(double) money,
  ) {
    if (report.fixedExpenses.isEmpty) {
      return [_emptySection(labels.fixedBreakdown)];
    }
    return _chunkedTables(
      title: labels.fixedBreakdown,
      headers: [labels.concept, labels.dueDate, labels.paidDate, labels.amount],
      rows: [
        for (final line in report.fixedExpenses)
          [
            line.name,
            _date(line.dueDate),
            _date(line.paidOn),
            money(line.amountMoney.amount),
          ],
      ],
    );
  }

  List<pw.Widget> _variableTables(
    BusinessFinanceReport report,
    BusinessIncomePdfLabels labels,
    String Function(double) money,
  ) {
    if (report.variableExpenses.isEmpty) {
      return [_emptySection(labels.variableBreakdown)];
    }
    return _chunkedTables(
      title: labels.variableBreakdown,
      headers: [labels.concept, labels.date, labels.amount],
      rows: [
        for (final line in report.variableExpenses)
          [line.name, _date(line.spentOn), money(line.amountMoney.amount)],
      ],
    );
  }

  /// Splits large expense lists into page-sized tables. A single table taller
  /// than the usable page area would force the PDF engine to stop after its
  /// maximum page count.
  List<pw.Widget> _chunkedTables({
    required String title,
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    const chunkSize = 18;
    final widgets = <pw.Widget>[];
    for (var start = 0; start < rows.length; start += chunkSize) {
      final end = start + chunkSize > rows.length
          ? rows.length
          : start + chunkSize;
      if (start == 0) {
        widgets.add(_sectionTitle(title));
      } else {
        widgets.add(pw.SizedBox(height: 8));
      }
      widgets.add(
        pw.TableHelper.fromTextArray(
          headers: headers,
          data: rows.sublist(start, end),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          headerStyle: pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
          ),
          cellStyle: const pw.TextStyle(fontSize: 8),
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 2,
          ),
        ),
      );
    }
    return widgets;
  }

  pw.Widget _sectionTitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Text(
      text,
      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
    ),
  );

  pw.Widget _emptySection(String title) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _sectionTitle(title),
      pw.Text('-', style: const pw.TextStyle(fontSize: 9)),
    ],
  );

  pw.Widget _signature(String label) => pw.Column(
    children: [
      pw.Container(
        width: 190,
        decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(width: 0.7)),
        ),
      ),
      pw.SizedBox(height: 4),
      pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
    ],
  );

  String _date(DateTime value) => _isoDate(value);

  String _dateTime(DateTime value) =>
      '${_isoDate(value)} ${_two(value.hour)}:${_two(value.minute)}';

  String _isoDate(DateTime value) =>
      '${value.year}-${_two(value.month)}-${_two(value.day)}';

  String _two(int value) => value.toString().padLeft(2, '0');
}
