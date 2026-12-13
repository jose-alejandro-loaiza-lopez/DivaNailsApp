import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../application/services/expense_service.dart';
import '../../../domain/entities/fixed_expense.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../utils/error_handler.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/smooth_scroll.dart';
import 'fixed_expense_dialog.dart';
import 'fixed_expense_payment_dialog.dart';

Future<bool?> showFixedExpensesManagerDialog(
  BuildContext context, {
  required ExpenseService service,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _FixedExpensesManagerDialog(service: service),
  );
}

class _FixedExpensesManagerDialog extends StatefulWidget {
  const _FixedExpensesManagerDialog({required this.service});

  final ExpenseService service;

  @override
  State<_FixedExpensesManagerDialog> createState() =>
      _FixedExpensesManagerDialogState();
}

class _FixedExpensesManagerDialogState
    extends State<_FixedExpensesManagerDialog> {
  List<FixedExpense> _expenses = const [];
  bool _loading = true;
  bool _changed = false;
  final _scrollCtrl = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final expenses = await widget.service.loadFixedExpenses();
      if (mounted) setState(() => _expenses = expenses);
    } catch (error) {
      ErrorHandler.show(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(l10n.expensesFixedListTitle),
      content: SizedBox(
        width: 640,
        height: 520,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.expensesAddFixed),
                onPressed: _add,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _expenses.isEmpty
                  ? Center(child: Text(l10n.expensesNoFixed))
                  : ListView.separated(
                      controller: _scrollCtrl,
                      itemCount: _expenses.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final expense = _expenses[index];
                        return ListTile(
                          leading: Icon(
                            expense.active
                                ? Icons.repeat
                                : Icons.pause_circle_outline,
                          ),
                          title: Text(expense.name),
                          subtitle: Text(
                            '${_frequencyLabel(l10n, expense.frequency)} · '
                            '\$${formatPriceWithDots(expense.amount)}'
                            '${expense.endDate == null ? '' : ' · '
                                      '${l10n.expensesEndDate}: '
                                      '${DateFormat('d/M/yyyy', locale).format(expense.endDate!)}'}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: expense.active,
                                onChanged: (value) => _toggle(expense, value),
                              ),
                              IconButton(
                                tooltip: l10n.expensesPaymentTitle,
                                icon: const Icon(Icons.payments_outlined),
                                onPressed: () => _pay(expense),
                              ),
                              IconButton(
                                tooltip: l10n.commonEdit,
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _edit(expense),
                              ),
                              IconButton(
                                tooltip: l10n.commonDelete,
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _delete(expense),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, _changed),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }

  String _frequencyLabel(AppLocalizations l10n, ExpenseFrequency frequency) {
    return switch (frequency) {
      ExpenseFrequency.weekly => l10n.expensesWeekly,
      ExpenseFrequency.biweekly => l10n.expensesBiweekly,
      ExpenseFrequency.monthly => l10n.expensesMonthly,
    };
  }

  Future<void> _add() async {
    final saved = await showFixedExpenseDialog(
      context,
      service: widget.service,
    );
    if (saved == true) {
      _changed = true;
      await _load();
    }
  }

  Future<void> _edit(FixedExpense expense) async {
    final saved = await showFixedExpenseDialog(
      context,
      service: widget.service,
      expense: expense,
    );
    if (saved == true) {
      _changed = true;
      await _load();
    }
  }

  Future<void> _pay(FixedExpense expense) async {
    final saved = await showFixedExpensePaymentDialog(
      context,
      service: widget.service,
      expense: expense,
    );
    if (saved == true) {
      _changed = true;
      await _load();
    }
  }

  Future<void> _toggle(FixedExpense expense, bool active) async {
    try {
      await widget.service.setFixedExpenseActive(expense.id!, active);
      _changed = true;
      await _load();
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _delete(FixedExpense expense) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.expensesDeleteConfirmTitle),
        content: Text(l10n.expensesDeleteConfirmContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.service.deleteFixedExpense(expense.id!);
      _changed = true;
      await _load();
    } catch (error) {
      ErrorHandler.show(error);
    }
  }
}
