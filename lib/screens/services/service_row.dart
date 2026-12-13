import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

class ServiceRowControllers {
  final TextEditingController name = TextEditingController();
  final TextEditingController price = TextEditingController();
  final FocusNode nameFocus = FocusNode();
  final FocusNode priceFocus = FocusNode();

  void dispose() {
    name.dispose();
    price.dispose();
    nameFocus.dispose();
    priceFocus.dispose();
  }
}

class ServiceHeaderRow extends StatelessWidget {
  final List<String> columns;
  final List<int> flexes;

  const ServiceHeaderRow({
    super.key,
    required this.columns,
    required this.flexes,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < columns.length; i++)
            Expanded(
              flex: flexes[i],
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.centerLeft,
                child: Text(
                  columns[i],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 6),
          const SizedBox(width: 42),
        ],
      ),
    );
  }
}

class ServiceRow extends StatefulWidget {
  final ServiceRowControllers controllers;
  final bool even;
  final VoidCallback? onDelete;
  final Future<void> Function() onSave;

  const ServiceRow({
    super.key,
    required this.controllers,
    required this.even,
    this.onDelete,
    required this.onSave,
  });

  @override
  State<ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends State<ServiceRow> {
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    widget.controllers.nameFocus.addListener(_onNameFocusLost);
    widget.controllers.priceFocus.addListener(_onPriceFocusLost);
  }

  @override
  void dispose() {
    widget.controllers.nameFocus.removeListener(_onNameFocusLost);
    widget.controllers.priceFocus.removeListener(_onPriceFocusLost);
    super.dispose();
  }

  void _onNameFocusLost() {
    if (!widget.controllers.nameFocus.hasFocus) _handleSave();
  }

  void _onPriceFocusLost() {
    if (!widget.controllers.priceFocus.hasFocus) _handleSave();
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
        color: widget.even ? theme.colorScheme.surface : Colors.transparent,
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: TextField(
                controller: widget.controllers.name,
                focusNode: widget.controllers.nameFocus,
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: TextField(
                controller: widget.controllers.price,
                focusNode: widget.controllers.priceFocus,
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(fontSize: 14),
                keyboardType: TextInputType.number,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 42,
            height: 48,
            alignment: Alignment.centerLeft,
            child: widget.onDelete != null
                ? IconButton(
                    tooltip: l10n.tooltipDeleteService,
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
