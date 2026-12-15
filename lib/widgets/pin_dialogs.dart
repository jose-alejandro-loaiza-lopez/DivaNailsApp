import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/pin_settings_service.dart';

/// Prompts for the configured PIN and returns `true` when it matches.
Future<bool?> showPinVerificationDialog(
  BuildContext context, {
  required PinSettingsService service,
  required String title,
  required String message,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PinVerificationDialog(
      service: service,
      title: title,
      message: message,
    ),
  );
}

/// Asks for a new PIN (and optionally the current one) and saves it.
///
/// When [requireCurrent] is true the current PIN is verified before the new
/// PIN is stored. Returns `true` when the PIN was saved.
Future<bool?> showSetPinDialog(
  BuildContext context, {
  required PinSettingsService service,
  required String title,
  required String message,
  bool requireCurrent = false,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _SetPinDialog(
      service: service,
      title: title,
      message: message,
      requireCurrent: requireCurrent,
    ),
  );
}

class _PinField extends StatefulWidget {
  const _PinField({
    required this.controller,
    required this.label,
    this.onSubmitted,
    this.allowReveal = false,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onSubmitted;
  final bool allowReveal;

  @override
  State<_PinField> createState() => _PinFieldState();
}

class _PinFieldState extends State<_PinField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: widget.controller,
      autofocus: true,
      obscureText: _obscure,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      maxLength: 6,
      decoration: InputDecoration(
        labelText: widget.label,
        counterText: '',
        suffixIcon: widget.allowReveal
            ? IconButton(
                tooltip: _obscure ? l10n.pinShow : l10n.pinHide,
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
      onSubmitted: widget.onSubmitted,
    );
  }
}

class _PinVerificationDialog extends StatefulWidget {
  const _PinVerificationDialog({
    required this.service,
    required this.title,
    required this.message,
  });

  final PinSettingsService service;
  final String title;
  final String message;

  @override
  State<_PinVerificationDialog> createState() => _PinVerificationDialogState();
}

class _PinVerificationDialogState extends State<_PinVerificationDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final pin = _controller.text.trim();
    if (!PinSettingsService.isValidPin(pin)) {
      setState(() => _error = l10n.pinInvalidLength);
      return;
    }
    if (!widget.service.verifyPin(pin)) {
      setState(() {
        _error = l10n.pinIncorrect;
        _controller.clear();
      });
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message),
            const SizedBox(height: 14),
            _PinField(
              controller: _controller,
              label: l10n.pinFieldLabel,
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonAccept)),
      ],
    );
  }
}

class _SetPinDialog extends StatefulWidget {
  const _SetPinDialog({
    required this.service,
    required this.title,
    required this.message,
    required this.requireCurrent,
  });

  final PinSettingsService service;
  final String title;
  final String message;
  final bool requireCurrent;

  @override
  State<_SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<_SetPinDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (widget.requireCurrent &&
        !widget.service.verifyPin(_currentController.text.trim())) {
      setState(() => _error = l10n.pinIncorrect);
      return;
    }
    final pin = _newController.text.trim();
    if (!PinSettingsService.isValidPin(pin)) {
      setState(() => _error = l10n.pinInvalidLength);
      return;
    }
    if (_confirmController.text.trim() != pin) {
      setState(() => _error = l10n.pinMismatch);
      return;
    }
    try {
      if (widget.requireCurrent) {
        await widget.service.changePin(pin);
      } else {
        await widget.service.enableWithPin(pin);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.pinInvalidLength);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message),
            const SizedBox(height: 14),
            if (widget.requireCurrent) ...[
              _PinField(
                controller: _currentController,
                label: l10n.pinCurrentLabel,
                allowReveal: true,
              ),
              const SizedBox(height: 10),
            ],
            _PinField(
              controller: _newController,
              label: widget.requireCurrent
                  ? l10n.pinNewLabel
                  : l10n.pinFieldLabel,
              onSubmitted: (_) => _submit(),
              allowReveal: true,
            ),
            const SizedBox(height: 10),
            _PinField(
              controller: _confirmController,
              label: l10n.pinConfirmLabel,
              onSubmitted: (_) => _submit(),
              allowReveal: true,
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonAccept)),
      ],
    );
  }
}
