import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_container.dart';
import '../../application/services/business_income_pdf_service.dart';
import '../../domain/entities/business_finance_report.dart';
import '../../domain/entities/business_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/app_data.dart';
import '../../services/export_settings_service.dart';
import '../../utils/error_handler.dart';
import '../../utils/formatters.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/smooth_scroll.dart';
import 'business_income_controller.dart';
import 'business_profile_dialog.dart';

class BusinessIncomeScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const BusinessIncomeScreen({super.key, this.container, this.appData});

  @override
  State<BusinessIncomeScreen> createState() => _BusinessIncomeScreenState();
}

class _BusinessIncomeScreenState extends State<BusinessIncomeScreen> {
  late final AppContainer _container;
  late final AppData _appData;
  late final BusinessIncomeController _controller;
  late final DataChangeTracker _changes;
  final _scrollCtrl = SmoothScrollController();
  BusinessProfile? _profile;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _controller = BusinessIncomeController(_container.businessFinance);
    _changes = DataChangeTracker(source: _appData);
    _appData.addListener(_onAppDataChanged);
    _loadProfile();
    _controller.initialize();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _container.businessProfile.load();
      if (mounted) setState(() => _profile = profile);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  void _onAppDataChanged() {
    final changed = _changes.poll();
    if (changed.isEmpty) return;
    final relevant =
        changed.contains(DataDomain.appointments) ||
        changed.contains(DataDomain.manicurists) ||
        changed.contains(DataDomain.expenses);
    if (relevant) {
      _controller.refresh(
        refreshCatalogs: changed.contains(DataDomain.manicurists),
      );
    }
    if (changed.contains(DataDomain.businessProfile)) {
      _loadProfile();
    }
  }

  @override
  void dispose() {
    _appData.removeListener(_onAppDataChanged);
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMonth() async {
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (_) => _MonthPickerDialog(month: _controller.month),
    );
    if (selected != null) _controller.selectMonth(selected);
  }

  Future<void> _pickFrom() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _controller.from,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: Localizations.localeOf(context),
    );
    if (selected != null) _controller.setFrom(selected);
  }

  Future<void> _pickTo() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _controller.to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: Localizations.localeOf(context),
    );
    if (selected != null) _controller.setTo(selected);
  }

  Future<void> _editProfile() async {
    final current = _profile ?? await _container.businessProfile.load();
    if (!mounted) return;
    final saved = await showBusinessProfileDialog(
      context,
      service: _container.businessProfile,
      profile: current,
    );
    if (saved != null) {
      setState(() => _profile = saved);
      _appData.notifyChanged([DataDomain.businessProfile]);
    }
  }

  Future<void> _exportPdf() async {
    final report = _controller.report;
    if (report == null) return;
    final l10n = AppLocalizations.of(context);
    var profile = _profile ?? await _container.businessProfile.load();
    if (!mounted) return;
    if (!profile.isReadyForPdf) {
      final saved = await showBusinessProfileDialog(
        context,
        service: _container.businessProfile,
        profile: profile,
      );
      if (saved == null) {
        if (mounted) {
          ErrorHandler.showMessage(l10n.incomeProfileRequired, isError: true);
        }
        return;
      }
      profile = saved;
      if (mounted) setState(() => _profile = saved);
    }
    if (!mounted) return;
    setState(() => _exporting = true);
    try {
      final file = await _container.incomePdf.export(
        directory: ExportSettingsService.instance.effectiveExportPath,
        report: report,
        profile: profile,
        labels: _pdfLabels(l10n),
      );
      ErrorHandler.showMessage(l10n.incomePdfExported(file.path));
    } catch (error) {
      ErrorHandler.show(error);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  BusinessIncomePdfLabels _pdfLabels(AppLocalizations l10n) {
    return BusinessIncomePdfLabels(
      title: l10n.incomePdfTitle,
      period: l10n.incomePdfPeriod,
      generated: l10n.incomePdfGenerated,
      business: l10n.incomePdfBusiness,
      concept: l10n.incomePdfConcept,
      amount: l10n.incomePdfAmount,
      grossIncome: l10n.incomeGross,
      paymentsReceived: l10n.incomePaymentsReceived,
      manicuristPayments: l10n.incomeManicuristPay,
      fixedExpenses: l10n.incomeFixed,
      variableExpenses: l10n.incomeVariable,
      totalExpenses: l10n.incomeTotalExpenses,
      netIncome: l10n.incomeNet,
      netMargin: l10n.incomeMargin,
      appointments: l10n.incomeAppointments,
      appointmentsWithoutManicurist: l10n.incomeWithoutManicurist,
      noManicuristNote: l10n.incomePdfNoManicuristNote,
      methodologyNote: l10n.incomePdfMethodology,
      fixedBreakdown: l10n.incomeFixedBreakdown,
      variableBreakdown: l10n.incomeVariableBreakdown,
      manicuristBreakdown: l10n.incomeManicuristBreakdown,
      date: l10n.incomePdfDate,
      dueDate: l10n.incomePdfDueDate,
      paidDate: l10n.incomePdfPaidDate,
      percentage: l10n.incomePdfPercentage,
      representativeSignature: l10n.incomePdfSignatureRepresentative,
      accountantSignature: l10n.incomePdfSignatureAccountant,
      taxId: l10n.incomePdfTaxId,
      representative: l10n.incomePdfRepresentative,
      address: l10n.incomePdfAddress,
      city: l10n.incomePdfCity,
      phone: l10n.incomePdfPhone,
      email: l10n.incomePdfEmail,
      page: (current, total) => l10n.incomePdfPage(current, total),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.incomeTitle),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l10n.incomeBusinessData,
            icon: const Icon(Icons.business_outlined),
            onPressed: _editProfile,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.error != null) {
            return ErrorRetryView(
              message: l10n.errorLoadIncome,
              onRetry: _controller.refresh,
            );
          }
          if (_controller.loading && _controller.report == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final report = _controller.report;
          if (report == null) return const SizedBox.shrink();
          return ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(12),
            children: [
              _periodSelector(context),
              const SizedBox(height: 12),
              _summary(context, report),
              if (report.hasAppointmentsWithoutManicurist) ...[
                const SizedBox(height: 8),
                _Note(text: l10n.incomeNoManicuristNote),
              ],
              const SizedBox(height: 16),
              _manicurists(context, report),
              const SizedBox(height: 12),
              _expenses(context, report),
              const SizedBox(height: 16),
              _exportCard(context),
            ],
          );
        },
      ),
    );
  }

  Widget _periodSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final label = DateFormat('MMMM yyyy', locale).format(_controller.month);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SegmentedButton<IncomeDateMode>(
              segments: [
                ButtonSegment(
                  value: IncomeDateMode.month,
                  label: Text(l10n.incomeModeMonth),
                  icon: const Icon(Icons.calendar_month),
                ),
                ButtonSegment(
                  value: IncomeDateMode.range,
                  label: Text(l10n.incomeModeRange),
                  icon: const Icon(Icons.date_range),
                ),
              ],
              selected: {_controller.mode},
              onSelectionChanged: (selection) =>
                  _controller.selectMode(selection.first),
            ),
            const SizedBox(height: 10),
            if (_controller.mode == IncomeDateMode.month)
              Row(
                children: [
                  IconButton(
                    tooltip: l10n.previousMonth,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _controller.previousMonth,
                  ),
                  Expanded(
                    child: Center(
                      child: TextButton.icon(
                        icon: const Icon(Icons.edit_calendar),
                        label: Text(
                          label[0].toUpperCase() + label.substring(1),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: _pickMonth,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.nextMonth,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _controller.nextMonth,
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event),
                      label: Text(
                        '${l10n.dateFrom}: '
                        '${DateFormat('d/M/yyyy', locale).format(_controller.from)}',
                      ),
                      onPressed: _pickFrom,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event),
                      label: Text(
                        '${l10n.dateTo}: '
                        '${DateFormat('d/M/yyyy', locale).format(_controller.to)}',
                      ),
                      onPressed: _pickTo,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _IncomeMetric(
          label: l10n.incomeGross,
          value: '\$${formatPriceWithDots(report.grossMoney.amount)}',
        ),
        _IncomeMetric(
          label: l10n.incomeManicuristPay,
          value: '\$${formatPriceWithDots(report.manicuristPayMoney.amount)}',
        ),
        _IncomeMetric(
          label: l10n.incomeFixed,
          value: '\$${formatPriceWithDots(report.fixedExpensesMoney.amount)}',
        ),
        _IncomeMetric(
          label: l10n.incomeVariable,
          value:
              '\$${formatPriceWithDots(report.variableExpensesMoney.amount)}',
        ),
        _IncomeMetric(
          label: l10n.incomeTotalExpenses,
          value: '\$${formatPriceWithDots(report.totalExpensesMoney.amount)}',
        ),
        _IncomeMetric(
          label: l10n.incomeNet,
          value: '\$${formatPriceWithDots(report.netIncomeMoney.amount)}',
          emphasized: true,
        ),
        _IncomeMetric(
          label: l10n.incomeMargin,
          value: report.netMargin == null
              ? '-'
              : '${report.netMargin!.toStringAsFixed(1)}%',
        ),
      ],
    );
  }

  Widget _manicurists(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    if (report.manicurists.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.incomeManicuristBreakdown,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final line in report.manicurists)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(line.name)),
                    Text(
                      '${line.appointments} · ${formatPrice(line.percentage)}%',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '\$${formatPriceWithDots(line.payMoney.amount)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _expenses(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.incomeExpenseBreakdown,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.incomeFixedBreakdown,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (report.fixedExpenses.isEmpty)
              Text(l10n.incomeNoData)
            else
              for (final line in report.fixedExpenses)
                _ExpenseRow(
                  name: line.name,
                  date: DateFormat('d/M/yyyy', locale).format(line.paidOn),
                  amount: line.amountMoney.amount,
                ),
            const SizedBox(height: 8),
            Text(
              l10n.incomeVariableBreakdown,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (report.variableExpenses.isEmpty)
              Text(l10n.incomeNoData)
            else
              for (final line in report.variableExpenses)
                _ExpenseRow(
                  name: line.name,
                  date: DateFormat('d/M/yyyy', locale).format(line.spentOn),
                  amount: line.amountMoney.amount,
                ),
          ],
        ),
      ),
    );
  }

  Widget _exportCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.incomeProfileTitle,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.business_outlined),
              label: Text(l10n.incomeBusinessData),
              onPressed: _editProfile,
            ),
            FilledButton.icon(
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf),
              label: Text(l10n.incomeExportPdf),
              onPressed: _exporting ? null : _exportPdf,
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomeMetric extends StatelessWidget {
  const _IncomeMetric({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 190,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: emphasized
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({
    required this.name,
    required this.date,
    required this.amount,
  });

  final String name;
  final String date;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(name)),
          Text(date, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 12),
          Text(
            '\$${formatPriceWithDots(amount)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}

class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({required this.month});

  final DateTime month;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    _year = widget.month.year.clamp(2020, 2100);
    _month = widget.month.month;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(l10n.incomeSelectMonth),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _year <= 2020
                      ? null
                      : () => setState(() => _year--),
                ),
                Text(
                  '$_year',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _year >= 2100
                      ? null
                      : () => setState(() => _year++),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var month = 1; month <= 12; month++)
                  ChoiceChip(
                    label: Text(
                      DateFormat('MMM', locale).format(DateTime(_year, month)),
                    ),
                    selected: _month == month,
                    onSelected: (_) => setState(() => _month = month),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
          child: Text(l10n.commonAccept),
        ),
      ],
    );
  }
}
