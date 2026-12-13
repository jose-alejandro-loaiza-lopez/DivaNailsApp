import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/business_finance_report.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/services/number_to_words.dart';
import '../../utils/formatters.dart';

/// Localized labels used by the formal business income certification.
class BusinessIncomePdfLabels {
  const BusinessIncomePdfLabels({
    required this.title,
    required this.addressee,
    required this.period,
    required this.generated,
    required this.issuedAt,
    required this.intro,
    required this.concept,
    required this.amount,
    required this.incomeSection,
    required this.billedIncome,
    required this.paymentsReceived,
    required this.receivable,
    required this.expensesSection,
    required this.staffCompensation,
    required this.fixedExpenses,
    required this.variableExpenses,
    required this.totalCosts,
    required this.resultSection,
    required this.netIncome,
    required this.netMargin,
    required this.averageMonthlyIncome,
    required this.amountInWords,
    required this.currencySingular,
    required this.currencyPlural,
    required this.localeCode,
    required this.signatureRepresentative,
    required this.signatureAccountant,
    required this.accountantName,
    required this.accountantId,
    required this.methodologyNote,
    required this.emptyPeriod,
    required this.taxId,
    required this.representative,
    required this.representativeId,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.page,
  });

  final String title;
  final String addressee;
  final String period;
  final String generated;
  final String issuedAt;
  final String intro;
  final String concept;
  final String amount;
  final String incomeSection;
  final String billedIncome;
  final String paymentsReceived;
  final String receivable;
  final String expensesSection;
  final String staffCompensation;
  final String fixedExpenses;
  final String variableExpenses;
  final String totalCosts;
  final String resultSection;
  final String netIncome;
  final String netMargin;
  final String averageMonthlyIncome;
  final String amountInWords;
  final String currencySingular;
  final String currencyPlural;
  final String localeCode;
  final String signatureRepresentative;
  final String signatureAccountant;
  final String accountantName;
  final String accountantId;
  final String methodologyNote;
  final String emptyPeriod;
  final String taxId;
  final String representative;
  final String representativeId;
  final String address;
  final String city;
  final String phone;
  final String email;

  /// Receives the current and total page count.
  final String Function(int current, int total) page;
}

/// Builds and writes the formal income certification. Widgets are responsible
/// for validating the business profile before calling this service.
class BusinessIncomePdfService {
  BusinessIncomePdfService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  static final _navy = PdfColor.fromHex('#1F3A5F');
  static final _soft = PdfColor.fromHex('#F2F4F7');
  static final _line = PdfColor.fromHex('#D1D5DB');
  static final _muted = PdfColor.fromHex('#52606D');

  Future<Uint8List> build({
    required BusinessFinanceReport report,
    required BusinessProfile profile,
    required BusinessIncomePdfLabels labels,
  }) async {
    final document = pw.Document(
      title: labels.title,
      author: profile.legalName,
      subject: labels.title,
      creator: 'Diva Nails',
    );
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
    String money(double value) {
      final formatted = labels.localeCode.startsWith('en')
          ? _formatEnglishNumber(value)
          : formatPriceWithDots(value);
      return '$symbol $formatted';
    }

    final grossWords = _capitalize(
      amountInWords(
        report.grossCents,
        locale: labels.localeCode,
        currencySingular: labels.currencySingular,
        currencyPlural: labels.currencyPlural,
      ),
    );
    final netWords = _capitalize(
      amountInWords(
        report.netIncomeCents,
        locale: labels.localeCode,
        currencySingular: labels.currencySingular,
        currencyPlural: labels.currencyPlural,
      ),
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        maxPages: 20,
        theme: theme,
        margin: const pw.EdgeInsets.fromLTRB(46, 42, 46, 44),
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: _line, width: 0.6)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '${labels.generated}: ${_dateTime(generatedAt)}',
                style: pw.TextStyle(fontSize: 8, color: _muted),
              ),
              pw.Text(
                labels.page(context.pageNumber, context.pagesCount),
                style: pw.TextStyle(fontSize: 8, color: _muted),
              ),
            ],
          ),
        ),
        build: (context) => [
          _letterhead(profile, labels),
          pw.SizedBox(height: 18),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      labels.addressee,
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      '${labels.period}: ${_date(report.from)} - '
                      '${_date(report.to)}',
                      style: pw.TextStyle(fontSize: 9, color: _muted),
                    ),
                  ],
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    labels.issuedAt,
                    style: pw.TextStyle(fontSize: 8, color: _muted),
                  ),
                  pw.Text(
                    '${profile.city.isEmpty ? '' : '${profile.city}, '}'
                    '${_date(generatedAt)}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Center(
            child: pw.Text(
              labels.title.toUpperCase(),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
                letterSpacing: 0.8,
              ),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Container(height: 1.2, color: _navy),
          pw.SizedBox(height: 14),
          pw.Text(
            labels.intro,
            textAlign: pw.TextAlign.justify,
            style: const pw.TextStyle(fontSize: 9.5, lineSpacing: 2),
          ),
          pw.SizedBox(height: 14),
          _summary(report, labels, money),
          pw.SizedBox(height: 12),
          _wordsBox(labels, grossWords, netWords),
          if (report.isEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              labels.emptyPeriod,
              style: pw.TextStyle(fontSize: 8.5, color: PdfColors.orange800),
            ),
          ],
          pw.SizedBox(height: 12),
          _signatures(profile, labels),
          pw.SizedBox(height: 8),
          pw.Text(
            labels.methodologyNote,
            textAlign: pw.TextAlign.justify,
            style: pw.TextStyle(fontSize: 7.5, color: _muted, lineSpacing: 1.5),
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
        'DivaNails_Certificacion_Ingresos_${_isoDate(report.from)}_a_'
        '${_isoDate(report.to)}_$timestamp.pdf',
      ),
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  pw.Widget _letterhead(
    BusinessProfile profile,
    BusinessIncomePdfLabels labels,
  ) {
    final lines = <String>[
      if (profile.representativeName.isNotEmpty)
        '${labels.representative}: ${profile.representativeName}',
      if (profile.address.isNotEmpty) '${labels.address}: ${profile.address}',
      if (profile.city.isNotEmpty) '${labels.city}: ${profile.city}',
      if (profile.phone.isNotEmpty) '${labels.phone}: ${profile.phone}',
      if (profile.email.isNotEmpty) '${labels.email}: ${profile.email}',
    ];
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(height: 4, color: _navy),
        pw.SizedBox(height: 10),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    profile.legalName,
                    style: pw.TextStyle(
                      fontSize: 17,
                      fontWeight: pw.FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Wrap(
                    spacing: 12,
                    runSpacing: 2,
                    children: [
                      for (final line in lines)
                        pw.Text(
                          line,
                          style: pw.TextStyle(fontSize: 8.5, color: _muted),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 20),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  labels.taxId,
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    color: _muted,
                    letterSpacing: 0.4,
                  ),
                ),
                pw.Text(
                  profile.taxId.isEmpty ? '-' : profile.taxId,
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: _navy,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _summary(
    BusinessFinanceReport report,
    BusinessIncomePdfLabels labels,
    String Function(double) money,
  ) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _line, width: 0.6),
      ),
      child: pw.Column(
        children: [
          _sectionHeader(labels.incomeSection),
          _summaryRow(labels.billedIncome, money(report.grossMoney.amount)),
          _summaryRow(
            labels.paymentsReceived,
            money(report.paymentsReceivedMoney.amount),
          ),
          _summaryRow(
            labels.receivable,
            money(report.pendingCollectionMoney.amount),
          ),
          _sectionHeader(labels.expensesSection),
          _summaryRow(
            labels.staffCompensation,
            money(report.manicuristPayMoney.amount),
          ),
          _summaryRow(
            labels.fixedExpenses,
            money(report.fixedExpensesMoney.amount),
          ),
          _summaryRow(
            labels.variableExpenses,
            money(report.variableExpensesMoney.amount),
          ),
          _summaryRow(
            labels.totalCosts,
            money(report.totalCostsAndExpensesMoney.amount),
            bold: true,
          ),
          _sectionHeader(labels.resultSection),
          _summaryRow(
            labels.netIncome,
            money(report.netIncomeMoney.amount),
            bold: true,
            shaded: true,
          ),
          _summaryRow(
            labels.netMargin,
            report.netMargin == null
                ? '-'
                : '${report.netMargin!.toStringAsFixed(2)}%',
          ),
          _summaryRow(
            labels.averageMonthlyIncome,
            money(report.averageMonthlyGrossMoney.amount),
          ),
        ],
      ),
    );
  }

  pw.Widget _sectionHeader(String text) => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    color: _navy,
    child: pw.Text(
      text.toUpperCase(),
      style: pw.TextStyle(
        fontSize: 8.5,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
        letterSpacing: 0.6,
      ),
    ),
  );

  pw.Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    bool shaded = false,
  }) {
    final style = pw.TextStyle(
      fontSize: 9.5,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      color: bold ? _navy : PdfColors.black,
    );
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: pw.BoxDecoration(
        color: shaded ? _soft : null,
        border: pw.Border(bottom: pw.BorderSide(color: _line, width: 0.5)),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text(label, style: style)),
          pw.Text(value, style: style, textAlign: pw.TextAlign.right),
        ],
      ),
    );
  }

  pw.Widget _wordsBox(
    BusinessIncomePdfLabels labels,
    String grossWords,
    String netWords,
  ) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _soft,
        border: pw.Border.all(color: _line, width: 0.5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            labels.amountInWords.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 7.5,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
              letterSpacing: 0.5,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            '${labels.billedIncome}: $grossWords',
            style: const pw.TextStyle(fontSize: 8.5, lineSpacing: 1.5),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            '${labels.netIncome}: $netWords',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              lineSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _signatures(
    BusinessProfile profile,
    BusinessIncomePdfLabels labels,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: _signatureBlock(
            name: profile.representativeName,
            idLabel: labels.representativeId,
            idValue: profile.representativeId.isEmpty
                ? profile.taxId
                : profile.representativeId,
            role: labels.signatureRepresentative,
          ),
        ),
        pw.SizedBox(width: 40),
        pw.Expanded(
          child: _signatureBlock(
            name: labels.accountantName,
            idLabel: labels.accountantId,
            idValue: '',
            role: labels.signatureAccountant,
          ),
        ),
      ],
    );
  }

  pw.Widget _signatureBlock({
    required String name,
    required String idLabel,
    required String idValue,
    required String role,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 30),
        pw.Container(
          width: double.infinity,
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: _muted, width: 0.7)),
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          name,
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          idValue.isEmpty ? idLabel : '$idLabel: $idValue',
          style: pw.TextStyle(fontSize: 8, color: _muted),
        ),
        pw.SizedBox(height: 2),
        pw.Text(role, style: pw.TextStyle(fontSize: 8, color: _muted)),
      ],
    );
  }

  String _formatEnglishNumber(double value) {
    final raw = formatPrice(value);
    final negative = raw.startsWith('-');
    final unsigned = negative ? raw.substring(1) : raw;
    final parts = unsigned.split('.');
    final integer = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    final result = parts.length == 1 ? integer : '$integer.${parts[1]}';
    return negative ? '-$result' : result;
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  String _date(DateTime value) => _isoDate(value);

  String _dateTime(DateTime value) =>
      '${_isoDate(value)} ${_two(value.hour)}:${_two(value.minute)}';

  String _isoDate(DateTime value) =>
      '${value.year}-${_two(value.month)}-${_two(value.day)}';

  String _two(int value) => value.toString().padLeft(2, '0');
}
