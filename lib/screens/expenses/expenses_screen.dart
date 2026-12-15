import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_container.dart';
import '../../application/services/expense_service.dart';
import '../../domain/entities/expense_history_item.dart';
import '../../domain/entities/fixed_expense.dart';
import '../../domain/services/date_only.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/app_data.dart';
import '../../utils/error_handler.dart';
import '../../utils/formatters.dart';
import '../../widgets/dashboard/dashboard.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/smooth_scroll.dart';
import 'expense_history_dialog.dart';
import 'expenses_controller.dart';
import 'fixed_expense_dialog.dart';
import 'fixed_expenses_manager_dialog.dart';
import 'fixed_expense_payment_dialog.dart';
import 'variable_expense_dialog.dart';

class ExpensesScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const ExpensesScreen({super.key, this.container, this.appData});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  late final AppContainer _container;
  late final AppData _appData;
  late final ExpensesController _controller;
  late final DataChangeTracker _changes;
  final _scrollCtrl = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _controller = ExpensesController(_container.expenses);
    _changes = DataChangeTracker(source: _appData);
    _appData.addListener(_onAppDataChanged);
    _controller.initialize();
  }

  void _onAppDataChanged() {
    if (_changes.poll().contains(DataDomain.expenses)) {
      _controller.refresh();
    }
  }

  @override
  void dispose() {
    _appData.removeListener(_onAppDataChanged);
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _notifyExpensesChanged() {
    _appData.notifyChanged([DataDomain.expenses]);
  }

  Future<void> _openFixed([FixedExpense? expense]) async {
    final saved = await showFixedExpenseDialog(
      context,
      service: _container.expenses,
      expense: expense,
    );
    if (saved == true) _notifyExpensesChanged();
  }

  Future<void> _openVariable() async {
    final saved = await showVariableExpenseDialog(
      context,
      service: _container.expenses,
    );
    if (saved == true) _notifyExpensesChanged();
  }

  Future<void> _openFixedManager() async {
    await showFixedExpensesManagerDialog(context, service: _container.expenses);
    _notifyExpensesChanged();
  }

  Future<void> _openHistory() async {
    await showExpenseHistoryDialog(
      context,
      service: _container.expenses,
      from: _controller.from,
      to: _controller.to,
    );
    _notifyExpensesChanged();
  }

  Future<void> _pay(PendingFixedExpense pending) async {
    final saved = await showFixedExpensePaymentDialog(
      context,
      service: _container.expenses,
      expense: pending.expense,
      dueDate: pending.dueDate,
    );
    if (saved == true) _notifyExpensesChanged();
  }

  Future<void> _toggleFixed(FixedExpense expense) async {
    final l10n = AppLocalizations.of(context);
    try {
      await _container.expenses.setFixedExpenseActive(
        expense.id!,
        !expense.active,
      );
      if (expense.active) {
        ErrorHandler.showMessage(l10n.expensesFixedDeactivated);
      }
      _notifyExpensesChanged();
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.expensesTitle), centerTitle: true),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.error != null) {
            return ErrorRetryView(
              message: l10n.errorLoadExpenses,
              onRetry: _controller.refresh,
            );
          }
          if (_controller.loading && _controller.dashboard == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _body(context);
        },
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dashboard = _controller.dashboard;
    final locale = Localizations.localeOf(context).languageCode;
    final pending = dashboard?.pending ?? const <PendingFixedExpense>[];
    final today = dateOnly(DateTime.now());
    final overdue = pending
        .where((item) => item.dueDate.isBefore(today))
        .length;
    final history = dashboard?.history ?? const <ExpenseHistoryItem>[];
    String money(double value) => _money(value, locale);
    return SingleChildScrollView(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context),
              const SizedBox(height: 10),
              DashboardKpiGrid(
                children: [
                  DashboardKpiCard(
                    icon: Icons.repeat,
                    label: l10n.expensesFixedPaid,
                    value: money(dashboard?.fixedPaidMoney.amount ?? 0),
                  ),
                  DashboardKpiCard(
                    icon: Icons.shopping_bag_outlined,
                    label: l10n.expensesVariableTotal,
                    value: money(dashboard?.variableMoney.amount ?? 0),
                  ),
                  DashboardKpiCard(
                    icon: Icons.account_balance_wallet_outlined,
                    label: l10n.expensesTotal,
                    value: money(dashboard?.totalMoney.amount ?? 0),
                    emphasized: true,
                  ),
                  DashboardKpiCard(
                    icon: Icons.pending_actions_outlined,
                    label: l10n.expensesPendingTotal,
                    value: money(dashboard?.pendingMoney.amount ?? 0),
                    accent: Theme.of(context).colorScheme.tertiary,
                  ),
                  DashboardKpiCard(
                    icon: Icons.event_available_outlined,
                    label: l10n.dashboardPending,
                    value: '${pending.length}',
                  ),
                  DashboardKpiCard(
                    icon: Icons.warning_amber_outlined,
                    label: l10n.dashboardOverdue,
                    value: '$overdue',
                    accent: Theme.of(context).colorScheme.error,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 980;
                  final trend = _trendCard(context, dashboard);
                  final composition = _compositionCard(context, dashboard);
                  final upcoming = _upcomingCard(context, pending, today);
                  final recent = _recentCard(context, history);
                  if (!wide) {
                    return Column(
                      children: [
                        trend,
                        const SizedBox(height: 10),
                        composition,
                        const SizedBox(height: 10),
                        upcoming,
                        const SizedBox(height: 10),
                        recent,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          children: [trend, const SizedBox(height: 10), recent],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            composition,
                            const SizedBox(height: 10),
                            upcoming,
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final label = DateFormat('MMMM yyyy', locale).format(_controller.month);
    final period = Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: l10n.previousMonth,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_left),
          onPressed: _controller.previousMonth,
        ),
        Text(
          label[0].toUpperCase() + label.substring(1),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        IconButton(
          tooltip: l10n.currentMonth,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.today, size: 20),
          onPressed: _controller.currentMonth,
        ),
        IconButton(
          tooltip: l10n.nextMonth,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_right),
          onPressed: _controller.nextMonth,
        ),
      ],
    );
    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.add, size: 18),
          label: Text(l10n.expensesAddFixed),
          onPressed: () => _openFixed(),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.add_shopping_cart, size: 18),
          label: Text(l10n.expensesAddVariable),
          onPressed: _openVariable,
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.repeat, size: 18),
          label: Text(l10n.expensesFixedListTitle),
          onPressed: _openFixedManager,
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.history, size: 18),
          label: Text(l10n.expensesViewHistory),
          onPressed: _openHistory,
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
                children: [period, const SizedBox(height: 8), actions],
              );
            }
            return Row(
              children: [
                Expanded(child: period),
                const SizedBox(width: 12),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _trendCard(BuildContext context, ExpenseDashboard? dashboard) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final palette = dashboardPalette(Theme.of(context).colorScheme);
    final points = dashboard?.trend ?? const <ExpenseTrendPoint>[];
    return DashboardCard(
      title: l10n.expensesTrend,
      subtitle: l10n.expensesFixedVsVariable,
      child: DashboardGroupedBarChart(
        points: [
          for (final point in points)
            DashboardGroupedPoint(
              label: DateFormat('MMM', locale).format(point.month),
              primary: point.fixedMoney.amount,
              secondary: point.variableMoney.amount,
            ),
        ],
        primaryLabel: l10n.expensesFilterFixed,
        secondaryLabel: l10n.expensesFilterVariable,
        primaryColor: palette[0],
        secondaryColor: palette[1],
        formatValue: (value) => _compactMoney(value.toDouble(), locale),
        emptyLabel: l10n.expensesNoChartData,
      ),
    );
  }

  Widget _compositionCard(BuildContext context, ExpenseDashboard? dashboard) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final palette = dashboardPalette(Theme.of(context).colorScheme);
    return DashboardCard(
      title: l10n.expensesComposition,
      child: DashboardDonutBlock(
        segments: [
          DashboardDonutSegment(
            label: l10n.expensesFilterFixed,
            value: dashboard?.fixedPaidMoney.amount ?? 0,
            color: palette[0],
          ),
          DashboardDonutSegment(
            label: l10n.expensesFilterVariable,
            value: dashboard?.variableMoney.amount ?? 0,
            color: palette[1],
          ),
        ],
        centerLabel: l10n.expensesTotal,
        centerValue: _money(dashboard?.totalMoney.amount ?? 0, locale),
        formatValue: (value) => _money(value.toDouble(), locale),
        emptyLabel: l10n.expensesNoChartData,
      ),
    );
  }

  Widget _upcomingCard(
    BuildContext context,
    List<PendingFixedExpense> pending,
    DateTime today,
  ) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final sorted = [...pending]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return DashboardCard(
      title: l10n.expensesUpcoming,
      trailing: Text(
        '${pending.length}',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      child: sorted.isEmpty
          ? Text(l10n.expensesNoUpcoming, style: const TextStyle(fontSize: 12))
          : Column(
              children: [
                for (final item in sorted.take(8))
                  _UpcomingRow(
                    item: item,
                    overdue: item.dueDate.isBefore(today),
                    locale: locale,
                    onPay: () => _pay(item),
                    onEdit: () => _openFixed(item.expense),
                    onToggle: () => _toggleFixed(item.expense),
                  ),
              ],
            ),
    );
  }

  Widget _recentCard(BuildContext context, List<ExpenseHistoryItem> history) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final sorted = [...history]..sort(ExpenseHistoryItem.newestFirst);
    return DashboardCard(
      title: l10n.expensesRecentHistory,
      trailing: TextButton(
        onPressed: _openHistory,
        child: Text(l10n.expensesViewHistory),
      ),
      child: sorted.isEmpty
          ? Text(l10n.expensesNoHistory, style: const TextStyle(fontSize: 12))
          : Column(
              children: [
                for (final item in sorted.take(10))
                  _HistoryRow(item: item, locale: locale),
              ],
            ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.item,
    required this.overdue,
    required this.locale,
    required this.onPay,
    required this.onEdit,
    required this.onToggle,
  });

  final PendingFixedExpense item;
  final bool overdue;
  final String locale;
  final VoidCallback onPay;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            overdue ? Icons.warning_amber : Icons.event,
            size: 18,
            color: overdue
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.expense.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${DateFormat('d/M/yyyy', locale).format(item.dueDate)} · '
                  '${_money(item.expense.amount, locale)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: onPay,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(l10n.expensesMarkPaid),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
              } else if (value == 'toggle') {
                onToggle();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(l10n.commonEdit)),
              PopupMenuItem(
                value: 'toggle',
                child: Text(
                  item.expense.active
                      ? l10n.expensesDeactivate
                      : l10n.expensesActivate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item, required this.locale});

  final ExpenseHistoryItem item;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            item.kind == ExpenseKind.fixed
                ? Icons.repeat
                : Icons.shopping_bag_outlined,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  [
                    DateFormat('d/M/yyyy', locale).format(item.date),
                    if (item.hasUnitBreakdown)
                      '${l10n.expensesUnitsCount(item.quantity)} × '
                          '${_money(item.unitPriceMoney.amount, locale)}',
                  ].join(' · '),
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _money(item.amount, locale),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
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
