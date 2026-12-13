import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_container.dart';
import '../../domain/entities/expense_history_item.dart';
import '../../domain/entities/fixed_expense.dart';
import '../../domain/services/date_only.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/app_data.dart';
import '../../utils/error_handler.dart';
import '../../utils/formatters.dart';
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
          return ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(12),
            children: [
              _monthSelector(context),
              const SizedBox(height: 12),
              _summary(context),
              const SizedBox(height: 12),
              _actions(context),
              const SizedBox(height: 16),
              _upcoming(context),
              const SizedBox(height: 16),
              _recent(context),
            ],
          );
        },
      ),
    );
  }

  Widget _monthSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final label = DateFormat('MMMM yyyy', locale).format(_controller.month);
    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousMonth,
          icon: const Icon(Icons.chevron_left),
          onPressed: _controller.previousMonth,
        ),
        Expanded(
          child: Center(
            child: Text(
              label[0].toUpperCase() + label.substring(1),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.currentMonth,
          icon: const Icon(Icons.today),
          onPressed: _controller.currentMonth,
        ),
        IconButton(
          tooltip: l10n.nextMonth,
          icon: const Icon(Icons.chevron_right),
          onPressed: _controller.nextMonth,
        ),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dashboard = _controller.dashboard;
    final fixed = dashboard?.fixedPaidMoney.amount ?? 0;
    final variables = dashboard?.variableMoney.amount ?? 0;
    final total = dashboard?.totalMoney.amount ?? 0;
    final pending = dashboard?.pending.length ?? 0;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _MetricCard(
          icon: Icons.repeat,
          label: l10n.expensesFixedPaid,
          value: '\$${formatPriceWithDots(fixed)}',
        ),
        _MetricCard(
          icon: Icons.shopping_bag_outlined,
          label: l10n.expensesVariableTotal,
          value: '\$${formatPriceWithDots(variables)}',
        ),
        _MetricCard(
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.expensesTotal,
          value: '\$${formatPriceWithDots(total)}',
          emphasized: true,
        ),
        _MetricCard(
          icon: Icons.event_available_outlined,
          label: l10n.expensesUpcoming,
          value: '$pending',
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.expensesAddFixed),
          onPressed: () => _openFixed(),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.add_shopping_cart),
          label: Text(l10n.expensesAddVariable),
          onPressed: _openVariable,
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.repeat),
          label: Text(l10n.expensesFixedListTitle),
          onPressed: _openFixedManager,
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.history),
          label: Text(l10n.expensesViewHistory),
          onPressed: _openHistory,
        ),
      ],
    );
  }

  Widget _upcoming(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final pending =
        _controller.dashboard?.pending ?? const <PendingFixedExpense>[];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.expensesUpcoming,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (pending.isEmpty)
              Text(l10n.expensesNoUpcoming)
            else
              for (final item in pending.take(8))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    item.dueDate.isBefore(dateOnly(DateTime.now()))
                        ? Icons.warning_amber
                        : Icons.event,
                  ),
                  title: Text(item.expense.name),
                  subtitle: Text(
                    '${DateFormat('d/M/yyyy', locale).format(item.dueDate)} · '
                    '\$${formatPriceWithDots(item.expense.amount)}',
                  ),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      TextButton(
                        onPressed: () => _pay(item),
                        child: Text(l10n.expensesMarkPaid),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _openFixed(item.expense);
                          } else if (value == 'toggle') {
                            _toggleFixed(item.expense);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(l10n.commonEdit),
                          ),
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
                ),
          ],
        ),
      ),
    );
  }

  Widget _recent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final history =
        _controller.dashboard?.history ?? const <ExpenseHistoryItem>[];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.expensesRecentHistory,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _openHistory,
                  child: Text(l10n.expensesViewHistory),
                ),
              ],
            ),
            if (history.isEmpty)
              Text(l10n.expensesNoHistory)
            else
              for (final item in history.take(10))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    item.kind == ExpenseKind.fixed
                        ? Icons.repeat
                        : Icons.shopping_bag_outlined,
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    DateFormat('d/M/yyyy', locale).format(item.date),
                  ),
                  trailing: Text(
                    '\$${formatPriceWithDots(item.amount)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final IconData icon;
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
          Icon(
            icon,
            size: 22,
            color: emphasized
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
