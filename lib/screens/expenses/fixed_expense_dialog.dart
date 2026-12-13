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
import '../../widgets/smooth_scroll.dart';

Future<bool?> showFixedExpenseDialog(
  BuildContext context, {
  required ExpenseService service,
  FixedExpense? expense,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _FixedExpenseDialog(service: service, expense: expense),
  );
}

class _FixedExpenseDialog extends StatefulWidget {
  const _FixedExpenseDialog({required this.service, this.expense});

  final ExpenseService service;
  final FixedExpense? expense;

  @override
  State<_FixedExpenseDialog> createState() => _FixedExpenseDialogState();
}

class _FixedExpenseDialogState extends State<_FixedExpenseDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _amount;
  late final TextEditingController _weeklyDay;
  late final TextEditingController _firstDay;
  late final TextEditingController _secondDay;
  late final TextEditingController _monthlyDay;
  late ExpenseFrequency _frequency;
  late DateTime _startDate;
  DateTime? _endDate;
  late bool _active;
  final _scrollCtrl = SmoothScrollController();
  bool _saving = false;
  bool _hasPayments = false;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _name = TextEditingController(text: expense?.name ?? '');
    _description = TextEditingController(text: expense?.description ?? '');
    _amount = TextEditingController(
      text: expense == null ? '' : formatPrice(expense.amount),
    );
    _weeklyDay = TextEditingController(text: '${expense?.weeklyDay ?? 1}');
    _firstDay = TextEditingController(text: '${expense?.firstPayDay ?? 1}');
    _secondDay = TextEditingController(text: '${expense?.secondPayDay ?? 15}');
    _monthlyDay = TextEditingController(text: '${expense?.monthlyDay ?? 1}');
    _frequency = expense?.frequency ?? ExpenseFrequency.monthly;
    _startDate = expense?.startDate ?? dateOnly(DateTime.now());
    _endDate = expense?.endDate;
    _active = expense?.active ?? true;
    _loadPaymentState();
  }

  Future<void> _loadPaymentState() async {
    final id = widget.expense?.id;
    if (id == null) return;
    try {
      final count = await widget.service.countPaymentsForFixed(id);
      if (mounted && count > 0) setState(() => _hasPayments = true);
    } catch (_) {
      // Editing remains available; the schedule lock is an extra safeguard.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _amount.dispose();
    _weeklyDay.dispose();
    _firstDay.dispose();
    _secondDay.dispose();
    _monthlyDay.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(
        widget.expense == null ? l10n.expensesAddFixed : l10n.expensesEditFixed,
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          controller: _scrollCtrl,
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
                const SizedBox(height: 10),
                DropdownButtonFormField<ExpenseFrequency>(
                  initialValue: _frequency,
                  decoration: InputDecoration(
                    labelText: l10n.expensesFrequency,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: ExpenseFrequency.weekly,
                      child: Text(l10n.expensesWeekly),
                    ),
                    DropdownMenuItem(
                      value: ExpenseFrequency.biweekly,
                      child: Text(l10n.expensesBiweekly),
                    ),
                    DropdownMenuItem(
                      value: ExpenseFrequency.monthly,
                      child: Text(l10n.expensesMonthly),
                    ),
                  ],
                  onChanged: _hasPayments
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _frequency = value);
                          }
                        },
                ),
                if (_hasPayments)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.expensesScheduleLocked,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 10),
                if (_frequency == ExpenseFrequency.weekly)
                  DropdownButtonFormField<int>(
                    initialValue: int.tryParse(_weeklyDay.text) ?? 1,
                    decoration: InputDecoration(
                      labelText: l10n.expensesWeeklyDay,
                    ),
                    items: [
                      for (var day = 1; day <= 7; day++)
                        DropdownMenuItem(
                          value: day,
                          child: Text(
                            DateFormat(
                              'EEEE',
                              locale,
                            ).format(DateTime(2024, 1, day)),
                          ),
                        ),
                    ],
                    onChanged: _hasPayments
                        ? null
                        : (value) {
                            if (value != null) _weeklyDay.text = '$value';
                          },
                  ),
                if (_frequency == ExpenseFrequency.biweekly) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _firstDay,
                          enabled: !_hasPayments,
                          decoration: InputDecoration(
                            labelText: l10n.expensesFirstPayDay,
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _secondDay,
                          enabled: !_hasPayments,
                          decoration: InputDecoration(
                            labelText: l10n.expensesSecondPayDay,
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.expensesBiweeklyHint,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                if (_frequency == ExpenseFrequency.monthly) ...[
                  TextFormField(
                    controller: _monthlyDay,
                    enabled: !_hasPayments,
                    decoration: InputDecoration(
                      labelText: l10n.expensesMonthlyDay,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.expensesMonthlyHint,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.event),
                        label: Text(
                          '${l10n.expensesStartDate}: '
                          '${DateFormat('d/M/yyyy', locale).format(_startDate)}',
                        ),
                        onPressed: _hasPayments ? null : _pickStart,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.event_busy),
                        label: Text(
                          _endDate == null
                              ? l10n.expensesEndDate
                              : DateFormat(
                                  'd/M/yyyy',
                                  locale,
                                ).format(_endDate!),
                        ),
                        onPressed: _hasPayments ? null : _pickEnd,
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.expensesActive),
                  value: _active,
                  onChanged: (value) => setState(() => _active = value),
                ),
              ],
            ),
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

  Future<void> _pickStart() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: Localizations.localeOf(context),
    );
    if (selected != null) setState(() => _startDate = dateOnly(selected));
  }

  Future<void> _pickEnd() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate,
      firstDate: _startDate,
      lastDate: DateTime(2100),
      locale: Localizations.localeOf(context),
    );
    if (selected != null) setState(() => _endDate = dateOnly(selected));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final amount = parseDecimal(_amount.text);
    if (amount == null || amount < 0) return;
    final weeklyDay = int.tryParse(_weeklyDay.text) ?? 1;
    final firstDay = int.tryParse(_firstDay.text);
    final secondDay = int.tryParse(_secondDay.text);
    final monthlyDay = int.tryParse(_monthlyDay.text);
    final l10n = AppLocalizations.of(context);
    final lockedSchedule = _hasPayments ? widget.expense : null;
    final value = FixedExpense(
      id: widget.expense?.id,
      name: _name.text.trim(),
      description: _description.text.trim(),
      amountCents: Money.fromDouble(amount).cents,
      frequency: lockedSchedule?.frequency ?? _frequency,
      weeklyDay:
          lockedSchedule?.weeklyDay ??
          (_frequency == ExpenseFrequency.weekly ? weeklyDay : null),
      firstPayDay:
          lockedSchedule?.firstPayDay ??
          (_frequency == ExpenseFrequency.biweekly ? firstDay : null),
      secondPayDay:
          lockedSchedule?.secondPayDay ??
          (_frequency == ExpenseFrequency.biweekly ? secondDay : null),
      monthlyDay:
          lockedSchedule?.monthlyDay ??
          (_frequency == ExpenseFrequency.monthly ? monthlyDay : null),
      startDate: lockedSchedule?.startDate ?? _startDate,
      endDate: lockedSchedule?.endDate ?? _endDate,
      active: _active,
    );
    setState(() => _saving = true);
    try {
      await widget.service.saveFixedExpense(value);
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
