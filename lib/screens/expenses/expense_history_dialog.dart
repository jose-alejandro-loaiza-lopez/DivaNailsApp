import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../application/services/expense_service.dart';
import '../../../domain/entities/expense_history_item.dart';
import '../../../domain/entities/variable_expense.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../utils/error_handler.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/smooth_scroll.dart';
import 'variable_expense_dialog.dart';

Future<bool?> showExpenseHistoryDialog(
  BuildContext context, {
  required ExpenseService service,
  required DateTime from,
  required DateTime to,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _ExpenseHistoryDialog(service: service, from: from, to: to),
  );
}

class _ExpenseHistoryDialog extends StatefulWidget {
  const _ExpenseHistoryDialog({
    required this.service,
    required this.from,
    required this.to,
  });

  final ExpenseService service;
  final DateTime from;
  final DateTime to;

  @override
  State<_ExpenseHistoryDialog> createState() => _ExpenseHistoryDialogState();
}

class _ExpenseHistoryDialogState extends State<_ExpenseHistoryDialog> {
  final _search = TextEditingController();
  final _scrollCtrl = SmoothScrollController();
  ExpenseKind? _kind;
  List<ExpenseHistoryItem> _items = const [];
  bool _loading = true;
  bool _changed = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() => _loading = true);
    try {
      final items = await widget.service.loadHistory(
        from: widget.from,
        to: widget.to,
        kind: _kind,
        query: _search.text,
      );
      if (mounted && requestId == _requestId) {
        setState(() => _items = items);
      }
    } catch (error) {
      if (requestId == _requestId) ErrorHandler.show(error);
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(l10n.expensesHistoryTitle),
      content: SizedBox(
        width: 720,
        height: 560,
        child: Column(
          children: [
            TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: l10n.expensesSearchHint,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (_) => _load(),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.expensesFilterAll),
                  selected: _kind == null,
                  onSelected: (_) {
                    setState(() => _kind = null);
                    _load();
                  },
                ),
                ChoiceChip(
                  label: Text(l10n.expensesFilterFixed),
                  selected: _kind == ExpenseKind.fixed,
                  onSelected: (_) {
                    setState(() => _kind = ExpenseKind.fixed);
                    _load();
                  },
                ),
                ChoiceChip(
                  label: Text(l10n.expensesFilterVariable),
                  selected: _kind == ExpenseKind.variable,
                  onSelected: (_) {
                    setState(() => _kind = ExpenseKind.variable);
                    _load();
                  },
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                  ? Center(child: Text(l10n.expensesNoResults))
                  : ListView.separated(
                      controller: _scrollCtrl,
                      itemCount: _items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            item.kind == ExpenseKind.fixed
                                ? Icons.repeat
                                : Icons.shopping_bag_outlined,
                          ),
                          title: Text(item.name),
                          subtitle: Text(
                            [
                              DateFormat('d/M/yyyy', locale).format(item.date),
                              if (item.description.isNotEmpty) item.description,
                              if (item.hasUnitBreakdown)
                                '${l10n.expensesUnitsCount(item.quantity)} × '
                                    '\$${formatPriceWithDots(item.unitPriceMoney.amount)}',
                            ].join(' · '),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '\$${formatPriceWithDots(item.amount)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) => _onAction(value, item),
                                itemBuilder: (_) => [
                                  if (item.kind == ExpenseKind.variable)
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text(l10n.commonEdit),
                                    ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(l10n.commonDelete),
                                  ),
                                ],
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

  Future<void> _onAction(String action, ExpenseHistoryItem item) async {
    final l10n = AppLocalizations.of(context);
    if (action == 'edit' && item.kind == ExpenseKind.variable) {
      final saved = await showVariableExpenseDialog(
        context,
        service: widget.service,
        expense: VariableExpense(
          id: item.sourceId,
          name: item.name,
          description: item.description,
          amountCents: item.unitPriceCents ?? item.amountCents,
          quantity: item.quantity,
          spentOn: item.date,
        ),
      );
      if (saved == true) {
        _changed = true;
        await _load();
      }
      return;
    }
    if (action != 'delete') return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          item.kind == ExpenseKind.fixed
              ? l10n.expensesDeletePaymentConfirmTitle
              : l10n.expensesDeleteConfirmTitle,
        ),
        content: Text(
          item.kind == ExpenseKind.fixed
              ? l10n.expensesDeletePaymentConfirmContent
              : l10n.expensesDeleteConfirmContent,
        ),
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
      if (item.kind == ExpenseKind.fixed) {
        await widget.service.deleteFixedPayment(item.sourceId);
      } else {
        await widget.service.deleteVariableExpense(item.sourceId);
      }
      _changed = true;
      await _load();
    } catch (error) {
      ErrorHandler.show(error);
    }
  }
}
