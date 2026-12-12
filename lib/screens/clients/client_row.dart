import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import 'client_display.dart';
import 'client_row_controllers.dart';

typedef BirthdaySetter = void Function(int? day, int? month);

class ClientRow extends StatefulWidget {
  final ClientRowControllers controllers;
  final bool even;
  final double phoneW;
  final double birthW;
  final double locW;
  final int appointmentCount;
  final bool isBirthdayToday;
  final VoidCallback onTapCitas;
  final void Function(BirthdaySetter, int? currentDay, int? currentMonth)
  onEditBirthday;
  final VoidCallback? onDelete;
  final Future<void> Function() onSave;

  const ClientRow({
    super.key,
    required this.controllers,
    required this.even,
    required this.phoneW,
    required this.birthW,
    required this.locW,
    required this.appointmentCount,
    required this.isBirthdayToday,
    required this.onTapCitas,
    required this.onEditBirthday,
    this.onDelete,
    required this.onSave,
  });

  @override
  State<ClientRow> createState() => _ClientRowState();
}

class _ClientRowState extends State<ClientRow> {
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    widget.controllers.phoneFocus.addListener(_onFocusLost);
    widget.controllers.nameFocus.addListener(_onFocusLost);
    widget.controllers.lastNameFocus.addListener(_onFocusLost);
    widget.controllers.locationFocus.addListener(_onFocusLost);
  }

  @override
  void dispose() {
    widget.controllers.phoneFocus.removeListener(_onFocusLost);
    widget.controllers.nameFocus.removeListener(_onFocusLost);
    widget.controllers.lastNameFocus.removeListener(_onFocusLost);
    widget.controllers.locationFocus.removeListener(_onFocusLost);
    super.dispose();
  }

  void _onFocusLost() {
    final hasAnyFocus =
        widget.controllers.phoneFocus.hasFocus ||
        widget.controllers.nameFocus.hasFocus ||
        widget.controllers.lastNameFocus.hasFocus ||
        widget.controllers.locationFocus.hasFocus;
    if (!hasAnyFocus) _handleSave();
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
    final controllers = widget.controllers;
    final birthText = birthdayLabel(
      controllers.birthDay,
      controllers.birthMonth,
    );

    return Container(
      decoration: BoxDecoration(
        color: widget.even ? theme.colorScheme.surface : Colors.transparent,
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          _fixedTextCell(
            controllers.phone,
            controllers.phoneFocus,
            widget.phoneW,
            theme,
            TextInputType.phone,
          ),
          _textCell(
            controllers.name,
            controllers.nameFocus,
            2,
            theme,
            capitalize: true,
          ),
          _textCell(
            controllers.lastName,
            controllers.lastNameFocus,
            2,
            theme,
            capitalize: true,
          ),
          _citasCell(theme),
          _birthdayCell(birthText, widget.birthW, theme, l10n, () {
            widget.onEditBirthday(
              (day, month) {
                setState(() {
                  controllers.birthDay = day;
                  controllers.birthMonth = month;
                });
              },
              controllers.birthDay,
              controllers.birthMonth,
            );
          }),
          _fixedTextCell(
            controllers.location,
            controllers.locationFocus,
            widget.locW,
            theme,
            null,
            capitalize: true,
          ),
          const SizedBox(width: 6),
          Container(
            width: clientDeleteWidth - 6,
            height: 48,
            alignment: Alignment.centerLeft,
            child: widget.onDelete != null
                ? IconButton(
                    tooltip: l10n.tooltipDeleteClient,
                    onPressed: widget.onDelete,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: clientDeleteWidth - 6,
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

  Widget _citasCell(ThemeData theme) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(
        context,
      ).viewAppointments(widget.appointmentCount),
      child: GestureDetector(
        onTap: widget.onTapCitas,
        child: Container(
          width: 78,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Text(
            '${widget.appointmentCount}',
            style: TextStyle(
              fontSize: 14,
              color: widget.appointmentCount > 0
                  ? theme.colorScheme.primary
                  : theme.hintColor,
              fontWeight: widget.appointmentCount > 0 ? FontWeight.w600 : null,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _fixedTextCell(
    TextEditingController controller,
    FocusNode focus,
    double width,
    ThemeData theme,
    TextInputType? keyboard, {
    bool capitalize = false,
  }) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        focusNode: focus,
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: InputBorder.none,
        ),
        style: const TextStyle(fontSize: 14),
        keyboardType: keyboard,
        textCapitalization: capitalize
            ? TextCapitalization.words
            : TextCapitalization.none,
      ),
    );
  }

  Widget _textCell(
    TextEditingController controller,
    FocusNode focus,
    int flex,
    ThemeData theme, {
    bool capitalize = false,
  }) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: controller,
        focusNode: focus,
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: InputBorder.none,
        ),
        style: const TextStyle(fontSize: 14),
        textCapitalization: capitalize
            ? TextCapitalization.words
            : TextCapitalization.none,
      ),
    );
  }

  Widget _birthdayCell(
    String text,
    double width,
    ThemeData theme,
    AppLocalizations l10n,
    VoidCallback onTap,
  ) {
    final isToday = widget.isBirthdayToday;
    final background = isToday
        ? theme.colorScheme.tertiaryContainer
        : Colors.transparent;
    final foreground = isToday ? theme.colorScheme.onTertiaryContainer : null;

    return Semantics(
      button: true,
      label: text.isEmpty
          ? l10n.commonNoBirthday
          : '${l10n.headerBirthday} $text',
      child: SizedBox(
        width: width,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(color: background),
            child: Text(
              text.isEmpty ? 'DD/MM' : text,
              style: TextStyle(
                fontSize: 14,
                color: foreground ?? (text.isEmpty ? theme.hintColor : null),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
