import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../application/services/expense_service.dart';
import '../../../domain/entities/fixed_expense.dart';
import '../../../domain/services/date_only.dart';
import '../../../domain/services/money.dart';
import '../../../domain/services/number_parser.dart';
import '../../../domain/services/validators.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../utils/error_handler.dart';
import '../../../utils/formatters.dart';

Future<bool?> showFixedExpensePaymentDialog(
  BuildContext context, {
  required ExpenseService service,
  required FixedExpense expense,
  DateTime? dueDate,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _FixedExpensePaymentDialog(
      service: service,
      expense: expense,
      dueDate: dueDate,
    ),
  );
}

class _FixedExpensePaymentDialog extends StatefulWidget {
  const _FixedExpensePaymentDialog({
    required this.service,
    required this.expense,
    required this.dueDate,
  });

  final ExpenseService service;
  final FixedExpense expense;
  final DateTime? dueDate;

  @override
  State<_FixedExpensePaymentDialog> createState() =>
      _FixedExpensePaymentDialogState();
}

class _FixedExpensePaymentDialogState
    extends State<_FixedExpensePaymentDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late DateTime _paidOn;
  late DateTime _dueDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(text: formatPrice(widget.expense.amount));
    _notes = TextEditingController();
    _paidOn = dateOnly(DateTime.now());
    _dueDate = widget.dueDate ?? _paidOn;
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(l10n.expensesPaymentTitle),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.expense.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                icon: const Icon(Icons.event_note),
                label: Text(
                  '${l10n.expensesDueDate}: '
                  '${DateFormat('d/M/yyyy', locale).format(_dueDate)}',
                ),
                onPressed: _pickDueDate,
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(
                  '${l10n.expensesPaymentDate}: '
                  '${DateFormat('d/M/yyyy', locale).format(_paidOn)}',
                ),
                onPressed: _pickDate,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _notes,
                decoration: InputDecoration(labelText: l10n.expensesNotes),
                maxLines: 2,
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
      initialDate: _paidOn,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: Localizations.localeOf(context),
    );
    if (selected != null) setState(() => _paidOn = dateOnly(selected));
  }

  Future<void> _pickDueDate() async {
    final firstDate = dateOnly(widget.expense.startDate);
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate.isBefore(firstDate) ? firstDate : _dueDate,
      firstDate: firstDate,
      lastDate: DateTime(2100),
      locale: Localizations.localeOf(context),
    );
    if (selected != null) setState(() => _dueDate = dateOnly(selected));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final amount = parseDecimal(_amount.text);
    if (amount == null || amount < 0) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await widget.service.recordFixedPayment(
        expense: widget.expense,
        dueDate: _dueDate,
        paidOn: _paidOn,
        amountCents: Money.fromDouble(amount).cents,
        notes: _notes.text,
      );
      if (!mounted) return;
      ErrorHandler.showMessage(l10n.expensesPaymentSaved);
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
