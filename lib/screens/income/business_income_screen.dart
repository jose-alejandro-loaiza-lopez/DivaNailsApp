import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_container.dart';
import '../../application/services/business_income_pdf_service.dart';
import '../../application/services/business_income_xlsx_service.dart';
import '../../domain/entities/business_finance_report.dart';
import '../../domain/entities/business_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/app_data.dart';
import '../../services/export_settings_service.dart';
import '../../utils/error_handler.dart';
import '../../utils/formatters.dart';
import '../../widgets/dashboard/dashboard.dart';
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
  bool _exportingPdf = false;
  bool _exportingXlsx = false;

  bool get _exporting => _exportingPdf || _exportingXlsx;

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

  Future<BusinessProfile?> _readyProfile() async {
    final l10n = AppLocalizations.of(context);
    var profile = _profile ?? await _container.businessProfile.load();
    if (!mounted) return null;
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
        return null;
      }
      profile = saved;
      if (mounted) setState(() => _profile = saved);
    }
    return profile;
  }

  Future<void> _exportPdf() async {
    final report = _controller.report;
    if (report == null) return;
    final profile = await _readyProfile();
    if (profile == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _exportingPdf = true);
    try {
      final file = await _container.incomePdf.export(
        directory: ExportSettingsService.instance.effectiveExportPath,
        report: report,
        profile: profile,
        labels: _pdfLabels(l10n, profile, report),
      );
      ErrorHandler.showMessage(l10n.incomePdfExported(file.path));
    } catch (error) {
      ErrorHandler.show(error);
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  Future<void> _exportXlsx() async {
    final report = _controller.report;
    if (report == null) return;
    final profile = await _readyProfile();
    if (profile == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _exportingXlsx = true);
    try {
      final file = await _container.incomeXlsx.export(
        directory: ExportSettingsService.instance.effectiveExportPath,
        report: report,
        profile: profile,
        labels: _xlsxLabels(l10n),
      );
      ErrorHandler.showMessage(l10n.incomeXlsxExported(file.path));
    } catch (error) {
      ErrorHandler.show(error);
    } finally {
      if (mounted) setState(() => _exportingXlsx = false);
    }
  }

  BusinessIncomePdfLabels _pdfLabels(
    AppLocalizations l10n,
    BusinessProfile profile,
    BusinessFinanceReport report,
  ) {
    final locale = Localizations.localeOf(context).languageCode;
    final from = DateFormat.yMMMMd(locale).format(report.from);
    final to = DateFormat.yMMMMd(locale).format(report.to);
    final representativeId = profile.representativeId.trim().isEmpty
        ? profile.taxId
        : profile.representativeId;
    final isEnglish = locale.startsWith('en');
    final currency = _currencyNames(profile.currencyCode, isEnglish);
    return BusinessIncomePdfLabels(
      title: l10n.incomePdfTitle,
      addressee: l10n.incomePdfAddressee,
      period: l10n.incomePdfPeriod,
      generated: l10n.incomePdfGenerated,
      issuedAt: l10n.incomePdfIssuedAt,
      intro: l10n.incomePdfIntro(profile.legalName, representativeId, from, to),
      concept: l10n.incomePdfConcept,
      amount: l10n.incomePdfAmount,
      incomeSection: l10n.incomePdfIncomeSection,
      billedIncome: l10n.incomeBilled,
      paymentsReceived: l10n.incomePaymentsReceived,
      receivable: l10n.incomeReceivable,
      expensesSection: l10n.incomePdfExpensesSection,
      staffCompensation: l10n.incomeStaffCompensation,
      fixedExpenses: l10n.incomeFixed,
      variableExpenses: l10n.incomeVariable,
      totalCosts: l10n.incomeTotalCosts,
      resultSection: l10n.incomePdfResultSection,
      netIncome: l10n.incomeNet,
      netMargin: l10n.incomeMargin,
      averageMonthlyIncome: l10n.incomePdfAverageMonthly,
      amountInWords: l10n.incomePdfAmountInWords,
      currencySingular: currency.singular,
      currencyPlural: currency.plural,
      localeCode: locale,
      signatureRepresentative: l10n.incomePdfSignatureRepresentative,
      signatureAccountant: l10n.incomePdfSignatureAccountant,
      accountantName: l10n.incomePdfAccountantName,
      accountantId: l10n.incomePdfAccountantId,
      methodologyNote: l10n.incomePdfMethodology,
      emptyPeriod: l10n.incomePdfEmptyPeriod,
      taxId: l10n.incomePdfTaxId,
      representative: l10n.incomePdfRepresentative,
      representativeId: l10n.incomePdfRepresentativeId,
      address: l10n.incomePdfAddress,
      city: l10n.incomePdfCity,
      phone: l10n.incomePdfPhone,
      email: l10n.incomePdfEmail,
      page: (current, total) => l10n.incomePdfPage(current, total),
    );
  }

  BusinessIncomeXlsxLabels _xlsxLabels(AppLocalizations l10n) {
    return BusinessIncomeXlsxLabels(
      summarySheet: l10n.incomeXlsxSheetSummary,
      incomeSheet: l10n.incomeXlsxSheetIncome,
      expensesSheet: l10n.incomeXlsxSheetExpenses,
      staffSheet: l10n.incomeXlsxSheetStaff,
      business: l10n.incomePdfBusiness,
      taxId: l10n.incomePdfTaxId,
      representative: l10n.incomePdfRepresentative,
      address: l10n.incomePdfAddress,
      city: l10n.incomePdfCity,
      phone: l10n.incomePdfPhone,
      email: l10n.incomePdfEmail,
      currency: l10n.incomeCurrency,
      period: l10n.incomePdfPeriod,
      generated: l10n.incomePdfGenerated,
      concept: l10n.incomePdfConcept,
      amount: l10n.incomePdfAmount,
      total: l10n.incomeXlsxTotal,
      date: l10n.incomeXlsxDate,
      client: l10n.incomeXlsxClient,
      services: l10n.incomeXlsxServices,
      staff: l10n.incomeXlsxStaff,
      billed: l10n.incomeBilled,
      collected: l10n.incomePaymentsReceived,
      balance: l10n.incomeReceivable,
      type: l10n.incomeXlsxType,
      fixed: l10n.expensesFilterFixed,
      variable: l10n.expensesFilterVariable,
      description: l10n.expensesDescription,
      name: l10n.incomeXlsxName,
      percentage: l10n.incomePdfPercentage,
      compensation: l10n.incomeStaffCompensation,
      billedIncome: l10n.incomeBilled,
      paymentsReceived: l10n.incomePaymentsReceived,
      receivable: l10n.incomeReceivable,
      staffCompensation: l10n.incomeStaffCompensation,
      fixedExpenses: l10n.incomeFixed,
      variableExpenses: l10n.incomeVariable,
      totalCosts: l10n.incomeTotalCosts,
      netIncome: l10n.incomeNet,
      netMargin: l10n.incomeMargin,
      emptyPeriod: l10n.incomeEmptyPeriod,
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
          return _body(context, report);
        },
      ),
    );
  }

  Widget _body(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _periodHeader(context),
              const SizedBox(height: 10),
              _kpis(context, report),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 980;
                  final trend = _trendCard(context, report);
                  final composition = _compositionCard(context, report);
                  final team = _teamCard(context, report);
                  final summary = _summaryCard(context, report);
                  final collection = _collectionCard(context, report);
                  if (!wide) {
                    return Column(
                      children: [
                        trend,
                        const SizedBox(height: 10),
                        composition,
                        const SizedBox(height: 10),
                        team,
                        const SizedBox(height: 10),
                        summary,
                        const SizedBox(height: 10),
                        collection,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          children: [
                            trend,
                            const SizedBox(height: 10),
                            team,
                            const SizedBox(height: 10),
                            collection,
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            composition,
                            const SizedBox(height: 10),
                            summary,
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (report.isEmpty) ...[
                const SizedBox(height: 10),
                _EmptyBanner(text: l10n.incomeEmptyPeriod),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _periodHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final label = DateFormat('MMMM yyyy', locale).format(_controller.month);
    final periodControls = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<IncomeDateMode>(
          segments: [
            ButtonSegment(
              value: IncomeDateMode.month,
              label: Text(l10n.incomeModeMonth),
              icon: const Icon(Icons.calendar_month, size: 18),
            ),
            ButtonSegment(
              value: IncomeDateMode.range,
              label: Text(l10n.incomeModeRange),
              icon: const Icon(Icons.date_range, size: 18),
            ),
          ],
          selected: {_controller.mode},
          onSelectionChanged: (selection) =>
              _controller.selectMode(selection.first),
        ),
        if (_controller.mode == IncomeDateMode.month) ...[
          IconButton(
            tooltip: l10n.previousMonth,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_left),
            onPressed: _controller.previousMonth,
          ),
          TextButton.icon(
            icon: const Icon(Icons.edit_calendar, size: 18),
            label: Text(
              label[0].toUpperCase() + label.substring(1),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            onPressed: _pickMonth,
          ),
          IconButton(
            tooltip: l10n.nextMonth,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_right),
            onPressed: _controller.nextMonth,
          ),
        ] else ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.event, size: 18),
            label: Text(
              '${l10n.dateFrom}: '
              '${DateFormat('d/M/yyyy', locale).format(_controller.from)}',
            ),
            onPressed: _pickFrom,
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.event, size: 18),
            label: Text(
              '${l10n.dateTo}: '
              '${DateFormat('d/M/yyyy', locale).format(_controller.to)}',
            ),
            onPressed: _pickTo,
          ),
        ],
      ],
    );
    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.business_outlined, size: 18),
          label: Text(l10n.incomeBusinessData),
          onPressed: _editProfile,
        ),
        OutlinedButton.icon(
          icon: _exportingXlsx
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.table_view_outlined, size: 18),
          label: Text(l10n.incomeExportXlsx),
          onPressed: _exporting ? null : _exportXlsx,
        ),
        FilledButton.icon(
          icon: _exportingPdf
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.picture_as_pdf, size: 18),
          label: Text(l10n.incomeExportPdf),
          onPressed: _exporting ? null : _exportPdf,
        ),
      ],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 980) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [periodControls, const SizedBox(height: 8), actions],
              );
            }
            return Row(
              children: [
                Expanded(child: periodControls),
                const SizedBox(width: 12),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _kpis(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    String money(double value) => _money(value, locale);
    return DashboardKpiGrid(
      children: [
        DashboardKpiCard(
          icon: Icons.receipt_long_outlined,
          label: l10n.incomeBilled,
          value: money(report.grossMoney.amount),
          caption: '${report.appointmentCount} ${l10n.incomeMovementsCount}',
        ),
        DashboardKpiCard(
          icon: Icons.payments_outlined,
          label: l10n.incomePaymentsReceived,
          value: money(report.paymentsReceivedMoney.amount),
          caption: '${(report.collectionRate * 100).toStringAsFixed(0)}%',
        ),
        DashboardKpiCard(
          icon: Icons.hourglass_bottom,
          label: l10n.incomeReceivable,
          value: money(report.pendingCollectionMoney.amount),
          accent: Theme.of(context).colorScheme.tertiary,
        ),
        DashboardKpiCard(
          icon: Icons.groups_outlined,
          label: l10n.incomeStaffCompensation,
          value: money(report.manicuristPayMoney.amount),
          accent: Theme.of(context).colorScheme.tertiary,
        ),
        DashboardKpiCard(
          icon: Icons.repeat,
          label: l10n.incomeFixed,
          value: money(report.fixedExpensesMoney.amount),
        ),
        DashboardKpiCard(
          icon: Icons.shopping_bag_outlined,
          label: l10n.incomeVariable,
          value: money(report.variableExpensesMoney.amount),
        ),
        DashboardKpiCard(
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.incomeNet,
          value: money(report.netIncomeMoney.amount),
          emphasized: true,
          caption: report.netMargin == null
              ? null
              : '${l10n.incomeMargin}: '
                    '${report.netMargin!.toStringAsFixed(1)}%',
        ),
        DashboardKpiCard(
          icon: Icons.trending_up,
          label: l10n.incomePdfAverageMonthly,
          value: money(report.averageMonthlyGrossMoney.amount),
          accent: Theme.of(context).colorScheme.secondary,
        ),
      ],
    );
  }

  Widget _trendCard(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final points = _trendPoints(report, locale);
    final palette = dashboardPalette(Theme.of(context).colorScheme);
    return DashboardCard(
      title: l10n.dashboardIncomeTrend,
      subtitle: l10n.dashboardIncomeVsCollected,
      child: DashboardGroupedBarChart(
        points: points,
        primaryLabel: l10n.incomeBilled,
        secondaryLabel: l10n.incomePaymentsReceived,
        primaryColor: palette[0],
        secondaryColor: palette[1],
        formatValue: (value) => _compactMoney(value.toDouble(), locale),
        emptyLabel: l10n.dashboardNoData,
      ),
    );
  }

  List<DashboardGroupedPoint> _trendPoints(
    BusinessFinanceReport report,
    String locale,
  ) {
    if (report.incomeLines.isEmpty) return const [];
    final spanDays = report.to.difference(report.from).inDays + 1;
    final byMonth = spanDays > 62;
    final buckets = <DateTime, _TrendAccum>{};
    if (byMonth) {
      var cursor = DateTime(report.from.year, report.from.month);
      final end = DateTime(report.to.year, report.to.month);
      while (!cursor.isAfter(end)) {
        buckets[cursor] = const _TrendAccum();
        cursor = DateTime(cursor.year, cursor.month + 1);
      }
    } else {
      var cursor = report.from;
      while (!cursor.isAfter(report.to)) {
        buckets[DateTime(cursor.year, cursor.month, cursor.day)] =
            const _TrendAccum();
        cursor = cursor.add(const Duration(days: 7));
      }
    }
    for (final line in report.incomeLines) {
      final key = byMonth
          ? DateTime(line.date.year, line.date.month)
          : _weekStart(line.date, report.from);
      final current = buckets[key];
      if (current == null) continue;
      buckets[key] = current.add(line.billedCents, line.collectedCents);
    }
    final keys = buckets.keys.toList()..sort();
    return [
      for (final key in keys)
        DashboardGroupedPoint(
          label: DateFormat(byMonth ? 'MMM' : 'd/M', locale).format(key),
          primary: buckets[key]!.billedCents / 100,
          secondary: buckets[key]!.collectedCents / 100,
        ),
    ];
  }

  DateTime _weekStart(DateTime date, DateTime first) {
    final start = DateTime(first.year, first.month, first.day);
    final difference = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(start).inDays;
    return start.add(Duration(days: (difference ~/ 7) * 7));
  }

  Widget _compositionCard(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final palette = dashboardPalette(Theme.of(context).colorScheme);
    final net = report.netIncomeMoney.amount;
    final segments = <DashboardDonutSegment>[
      DashboardDonutSegment(
        label: l10n.incomeStaffCompensation,
        value: report.manicuristPayMoney.amount,
        color: palette[0],
      ),
      DashboardDonutSegment(
        label: l10n.incomeFixed,
        value: report.fixedExpensesMoney.amount,
        color: palette[1],
      ),
      DashboardDonutSegment(
        label: l10n.incomeVariable,
        value: report.variableExpensesMoney.amount,
        color: palette[2],
      ),
      if (net >= 0)
        DashboardDonutSegment(
          label: l10n.dashboardAvailable,
          value: net,
          color: dashboardSuccessColor(Theme.of(context)),
        ),
    ];
    final total = net >= 0
        ? report.grossMoney.amount
        : report.totalCostsAndExpensesMoney.amount;
    return DashboardCard(
      title: net >= 0
          ? l10n.dashboardIncomeDistribution
          : l10n.dashboardCostsDistribution,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardDonutBlock(
            segments: segments,
            centerLabel: net >= 0 ? l10n.incomeBilled : l10n.incomeTotalCosts,
            centerValue: _money(total, locale),
            formatValue: (value) => _money(value.toDouble(), locale),
            emptyLabel: l10n.dashboardNoData,
          ),
          if (net < 0) ...[
            const SizedBox(height: 8),
            Text(
              '${l10n.dashboardDeficit}: ${_money(net.abs(), locale)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _teamCard(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    if (report.manicurists.isEmpty) return const SizedBox.shrink();
    final palette = dashboardPalette(Theme.of(context).colorScheme);
    return DashboardCard(
      title: l10n.incomeStaffCompensation,
      subtitle: l10n.dashboardTeamByPerson,
      trailing: Text(
        _money(report.manicuristPayMoney.amount, locale),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      child: DashboardRankingList(
        items: [
          for (var index = 0; index < report.manicurists.length; index++)
            DashboardRankingItem(
              label: report.manicurists[index].name,
              value: report.manicurists[index].payMoney.amount,
              color: palette[index % palette.length],
            ),
        ],
        formatValue: (value) => _money(value.toDouble(), locale),
      ),
    );
  }

  Widget _summaryCard(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    String money(double value) => _money(value, locale);
    return DashboardCard(
      title: l10n.dashboardPeriodSummary,
      child: Column(
        children: [
          _SummaryRow(
            label: l10n.incomeBilled,
            value: money(report.grossMoney.amount),
          ),
          _SummaryRow(
            label: l10n.incomePaymentsReceived,
            value: money(report.paymentsReceivedMoney.amount),
          ),
          _SummaryRow(
            label: l10n.incomeReceivable,
            value: money(report.pendingCollectionMoney.amount),
          ),
          _SummaryRow(
            label: l10n.incomeStaffCompensation,
            value: money(report.manicuristPayMoney.amount),
          ),
          _SummaryRow(
            label: l10n.incomeFixed,
            value: money(report.fixedExpensesMoney.amount),
          ),
          _SummaryRow(
            label: l10n.incomeVariable,
            value: money(report.variableExpensesMoney.amount),
          ),
          _SummaryRow(
            label: l10n.incomeTotalCosts,
            value: money(report.totalCostsAndExpensesMoney.amount),
          ),
          _SummaryRow(
            label: l10n.incomeNet,
            value: money(report.netIncomeMoney.amount),
            emphasized: true,
          ),
          _SummaryRow(
            label: l10n.incomeMargin,
            value: report.netMargin == null
                ? '-'
                : '${report.netMargin!.toStringAsFixed(1)}%',
          ),
        ],
      ),
    );
  }

  Widget _collectionCard(BuildContext context, BusinessFinanceReport report) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return DashboardCard(
      title: l10n.dashboardCollection,
      child: DashboardProgressBar(
        label: l10n.incomePaymentsReceived,
        valueLabel: '${(report.collectionRate * 100).toStringAsFixed(1)}%',
        value: report.collectionRate,
        caption:
            '${l10n.incomePaymentsReceived}: '
            '${_money(report.paymentsReceivedMoney.amount, locale)} · '
            '${l10n.incomeReceivable}: '
            '${_money(report.pendingCollectionMoney.amount, locale)}',
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: emphasized ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
              color: emphasized ? theme.colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBanner extends StatelessWidget {
  const _EmptyBanner({required this.text});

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

class _TrendAccum {
  const _TrendAccum({this.billedCents = 0, this.collectedCents = 0});

  final int billedCents;
  final int collectedCents;

  _TrendAccum add(int billed, int collected) => _TrendAccum(
    billedCents: billedCents + billed,
    collectedCents: collectedCents + collected,
  );
}

String _money(double value, String locale) {
  final formatted = locale.startsWith('en')
      ? _formatEnglish(value)
      : formatPriceWithDots(value);
  return '\$$formatted';
}

String _formatEnglish(double value) {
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

({String singular, String plural}) _currencyNames(String code, bool english) {
  switch (code.trim().toUpperCase()) {
    case 'COP':
      return english
          ? (singular: 'Colombian peso', plural: 'Colombian pesos')
          : (singular: 'peso colombiano', plural: 'pesos colombianos');
    case 'USD':
      return english
          ? (singular: 'US dollar', plural: 'US dollars')
          : (singular: 'dólar', plural: 'dólares');
    case 'EUR':
      return english
          ? (singular: 'euro', plural: 'euros')
          : (singular: 'euro', plural: 'euros');
    case 'MXN':
      return english
          ? (singular: 'Mexican peso', plural: 'Mexican pesos')
          : (singular: 'peso mexicano', plural: 'pesos mexicanos');
    case 'ARS':
      return english
          ? (singular: 'Argentine peso', plural: 'Argentine pesos')
          : (singular: 'peso argentino', plural: 'pesos argentinos');
    case 'CLP':
      return english
          ? (singular: 'Chilean peso', plural: 'Chilean pesos')
          : (singular: 'peso chileno', plural: 'pesos chilenos');
    case 'DOP':
      return english
          ? (singular: 'Dominican peso', plural: 'Dominican pesos')
          : (singular: 'peso dominicano', plural: 'pesos dominicanos');
    case 'GBP':
      return english
          ? (singular: 'pound', plural: 'pounds')
          : (singular: 'libra', plural: 'libras');
    default:
      final name = code.trim().isEmpty ? 'COP' : code.trim().toUpperCase();
      return (singular: name, plural: name);
  }
}

String _compactMoney(double value, String locale) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 1000000000) {
    return '$sign\$${(abs / 1000000000).toStringAsFixed(1)}B';
  }
  if (abs >= 1000000) {
    return '$sign\$${(abs / 1000000).toStringAsFixed(1)}M';
  }
  if (abs >= 1000) {
    return '$sign\$${(abs / 1000).toStringAsFixed(0)}k';
  }
  return '$sign\$${abs.toStringAsFixed(0)}';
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
