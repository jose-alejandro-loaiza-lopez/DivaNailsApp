import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

class AppointmentHeaderRow extends StatelessWidget {
  final ValueNotifier<double> horaW,
      clienteW,
      telW,
      serviciosW,
      descW,
      manW,
      adicW,
      pagoW,
      totalW;
  final void Function(int, double) onDividerDrag;
  final VoidCallback onDividerDragEnd;
  const AppointmentHeaderRow({
    super.key,
    required this.horaW,
    required this.clienteW,
    required this.telW,
    required this.serviciosW,
    required this.descW,
    required this.manW,
    required this.adicW,
    required this.pagoW,
    required this.totalW,
    required this.onDividerDrag,
    required this.onDividerDragEnd,
  });

  static const double dividerWidth = 6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1),
        ),
      ),
      child: Row(
        children: [
          _hFixed(l10n.headerTime, horaW, theme),
          _div(0, theme),
          _hFixed(l10n.headerClient, clienteW, theme),
          _div(1, theme),
          _hFixed(l10n.headerPhone, telW, theme),
          _div(2, theme),
          _hFixed(l10n.headerServices, serviciosW, theme),
          _div(3, theme),
          _hFixed(l10n.headerManicurist, manW, theme),
          _div(4, theme),
          _hFixed(l10n.headerDescription, descW, theme),
          _div(5, theme),
          _hFixed(l10n.headerAdditional, adicW, theme),
          _div(6, theme),
          _hFixed(l10n.headerPayment, pagoW, theme),
          _div(7, theme),
          _hFixed(l10n.headerTotal, totalW, theme),
          _div(8, theme),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  Widget _div(int colIndex, ThemeData theme) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        onHorizontalDragUpdate: (d) => onDividerDrag(colIndex, d.delta.dx),
        onHorizontalDragEnd: (_) => onDividerDragEnd(),
        child: Container(
          width: dividerWidth,
          height: 48,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hFixed(
    String text,
    ValueNotifier<double> widthNotifier,
    ThemeData theme,
  ) {
    return ValueListenableBuilder<double>(
      valueListenable: widthNotifier,
      builder: (context, width, _) {
        return SizedBox(
          width: width,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        );
      },
    );
  }
}
