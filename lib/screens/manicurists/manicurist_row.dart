import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

class ManicuristRowControllers {
  final TextEditingController name = TextEditingController();
  final FocusNode nameFocus = FocusNode();
  String profitText = '40';

  void dispose() {
    name.dispose();
    nameFocus.dispose();
  }
}

class ManicuristRow extends StatefulWidget {
  final ManicuristRowControllers controllers;
  final bool isNewRow;
  final bool even;
  final VoidCallback? onDelete;
  final Future<void> Function() onSave;

  const ManicuristRow({
    super.key,
    required this.controllers,
    required this.isNewRow,
    required this.even,
    this.onDelete,
    required this.onSave,
  });

  @override
  State<ManicuristRow> createState() => _ManicuristRowState();
}

class _ManicuristRowState extends State<ManicuristRow> {
  bool _saving = false;
  final _profitFocus = FocusNode();
  final _profitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controllers.nameFocus.addListener(_onFocusLost);
    _profitFocus.addListener(_onFocusLost);
    _profitController.text = widget.controllers.profitText;
  }

  @override
  void didUpdateWidget(ManicuristRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controllers != widget.controllers) {
      _profitController.text = widget.controllers.profitText;
    }
  }

  @override
  void dispose() {
    widget.controllers.nameFocus.removeListener(_onFocusLost);
    _profitFocus.removeListener(_onFocusLost);
    _profitController.dispose();
    super.dispose();
  }

  void _onFocusLost() {
    final hasFocus =
        widget.controllers.nameFocus.hasFocus || _profitFocus.hasFocus;
    if (hasFocus) return;
    widget.controllers.profitText = _profitController.text;
    _handleSave();
  }

  Future<void> _handleSave() async {
    if (_saving) return;
    _saving = true;
    await widget.onSave();
    _saving = false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: widget.isNewRow
            ? theme.colorScheme.surfaceContainerLow
            : (widget.even ? theme.colorScheme.surface : Colors.transparent),
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: TextField(
              controller: widget.controllers.name,
              focusNode: widget.controllers.nameFocus,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: InputBorder.none,
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            flex: 1,
            child: TextField(
              controller: _profitController,
              focusNode: _profitFocus,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: InputBorder.none,
                suffixText: '%',
                suffixStyle: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              style: const TextStyle(fontSize: 14),
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 42,
            height: 48,
            alignment: Alignment.centerLeft,
            child: widget.onDelete != null
                ? IconButton(
                    tooltip: l10n.tooltipDeleteManicurist,
                    onPressed: widget.onDelete,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 42,
                      height: 48,
                    ),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: theme.colorScheme.error,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
