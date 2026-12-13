import 'package:flutter/material.dart';

import '../../domain/entities/appointment.dart';
import '../../domain/services/validators.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/formatters.dart';
import '../../widgets/smooth_scroll.dart';

class PaymentDialog extends StatefulWidget {
  final double total;
  final List<PaymentEntry> payments;
  const PaymentDialog({super.key, required this.total, required this.payments});

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  late Map<String, TextEditingController> _controllers;
  late Map<String, String?> _errorMessages;
  final _methods = PaymentEntry.allMethods;
  final _scrollCtrl = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _controllers = {};
    _errorMessages = {};
    for (final method in _methods) {
      final existing = widget.payments.cast<PaymentEntry?>().firstWhere(
        (p) => p?.method == method,
        orElse: () => null,
      );
      _controllers[method] = TextEditingController(
        text: existing != null ? formatPrice(existing.amount) : '',
      );
      _errorMessages[method] = null;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _scrollCtrl.dispose();
    super.dispose();
  }

  double get _assignedTotal {
    double sum = 0;
    for (final method in _methods) {
      final val = double.tryParse(
        _controllers[method]!.text.replaceAll(',', '.'),
      );
      sum += val ?? 0;
    }
    return sum;
  }

  List<PaymentEntry> _buildPayments() {
    final result = <PaymentEntry>[];
    for (final method in _methods) {
      final val = double.tryParse(
        _controllers[method]!.text.replaceAll(',', '.'),
      );
      if (val != null && val != 0) {
        result.add(PaymentEntry(method: method, amount: val));
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remaining = widget.total - _assignedTotal;
    return AlertDialog(
      title: Text(l10n.paymentConfigure('\$${formatPrice(widget.total)}')),
      content: SizedBox(
        width: 300,
        child: ListView(
          controller: _scrollCtrl,
          shrinkWrap: true,
          children: [
            for (int i = 0; i < _methods.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        _methods[i] == 'efectivo'
                            ? l10n.paymentCash
                            : PaymentEntry.allDisplayNames[i],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    const Text('\$ '),
                    Expanded(
                      child: TextField(
                        controller: _controllers[_methods[i]],
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          border: const OutlineInputBorder(),
                          hintText: '0',
                          errorText: _errorMessages[_methods[i]],
                          errorStyle: const TextStyle(fontSize: 11),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                          decimal: true,
                        ),
                        style: const TextStyle(fontSize: 14),
                        onChanged: (value) {
                          setState(() {
                            try {
                              InputValidators.parsePaymentAmount(value);
                              _errorMessages[_methods[i]] = null;
                            } on ValidationException catch (error) {
                              _errorMessages[_methods[i]] = error.message;
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                Text(
                  l10n.paymentRemaining,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${formatPrice(remaining)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: remaining.abs() <= 0.01
                        ? Colors.green
                        : Colors.red.shade700,
                  ),
                ),
              ],
            ),
            if (remaining < -0.01)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.paymentOverpay('\$${formatPrice(-remaining)}'),
                  style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
                ),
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
          onPressed: () {
            bool hasError = false;
            for (final method in _methods) {
              final text = _controllers[method]!.text.trim();
              try {
                InputValidators.parsePaymentAmount(text);
                _errorMessages[method] = null;
              } on ValidationException catch (error) {
                _errorMessages[method] = error.message;
                hasError = true;
              }
            }
            if (hasError) {
              setState(() {});
              return;
            }
            Navigator.pop(context, _buildPayments());
          },
          child: Text(l10n.commonAccept),
        ),
      ],
    );
  }
}
