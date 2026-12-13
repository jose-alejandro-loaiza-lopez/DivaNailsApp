import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../application/services/expense_service.dart';
import '../../../domain/entities/variable_expense.dart';
import '../../../domain/services/date_only.dart';
import '../../../domain/services/money.dart';
import '../../../domain/services/number_parser.dart';
import '../../../domain/services/validators.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../utils/error_handler.dart';
import '../../../utils/formatters.dart';

Future<bool?> showVariableExpenseDialog(
  BuildContext context, {
  required ExpenseService service,
  VariableExpense? expense,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _VariableExpenseDialog(service: service, expense: expense),
  );
}

class _VariableExpenseDialog extends StatefulWidget {
  const _VariableExpenseDialog({required this.service, this.expense});

  final ExpenseService service;
  final VariableExpense? expense;

  @override
  State<_VariableExpenseDialog> createState() => _VariableExpenseDialogState();
}

class _VariableExpenseDialogState extends State<_VariableExpenseDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _amount;
  late DateTime _date;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _name = TextEditingController(text: expense?.name ?? '');
    _description = TextEditingController(text: expense?.description ?? '');
    _amount = TextEditingController(
      text: expense == null ? '' : formatPrice(expense.amount),
    );
    _date = expense?.spentOn ?? dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(
        widget.expense == null
            ? l10n.expensesAddVariable
            : l10n.expensesEditVariable,
      ),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.expensesName),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.expensesValidationName
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _description,
                decoration: InputDecoration(
                  labelText: l10n.expensesDescription,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _amount,
                decoration: InputDecoration(
                  labelText: l10n.expensesAmount,
                  prefixText: '\$ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  final parsed = parseDecimal(value ?? '');
                  if (parsed == null || parsed < 0) {
                    return l10n.expensesValidationAmount;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(DateFormat('d/M/yyyy', locale).format(_date)),
                onPressed: _pickDate,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: Localizations.localeOf(context),
    );
    if (selected != null) setState(() => _date = dateOnly(selected));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final amount = parseDecimal(_amount.text);
    if (amount == null || amount < 0) return;
    final l10n = AppLocalizations.of(context);
    final value = VariableExpense(
      id: widget.expense?.id,
      name: _name.text.trim(),
      description: _description.text.trim(),
      amountCents: Money.fromDouble(amount).cents,
      spentOn: _date,
    );
    setState(() => _saving = true);
    try {
      await widget.service.saveVariableExpense(value);
      if (!mounted) return;
      ErrorHandler.showMessage(l10n.savedExpense);
      Navigator.pop(context, true);
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
