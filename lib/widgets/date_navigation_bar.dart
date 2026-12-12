import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/time_config.dart';

class DateNavigationBar extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback? onJumpBack21Days;
  final VoidCallback? onGoToToday;
  final VoidCallback? onTapDate;

  const DateNavigationBar({
    super.key,
    required this.selectedDate,
    required this.onPreviousDay,
    required this.onNextDay,
    this.onJumpBack21Days,
    this.onGoToToday,
    this.onTapDate,
  });

  String _daysAgoText(DateTime today, bool english) {
    final diff = today.difference(selectedDate).inDays;
    if (diff == 0) return english ? 'Today' : 'Hoy';
    if (diff == 1) return english ? 'Yesterday' : 'Ayer';
    if (diff > 1) return english ? '$diff days ago' : 'Hace $diff días';
    final abs = diff.abs();
    if (abs == 1) return english ? 'Tomorrow' : 'Mañana';
    return english ? 'In $abs days' : 'En $abs días';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isEnglish = locale == 'en';
    final today = TimeConfig.today();
    final isToday =
        selectedDate.year == today.year &&
        selectedDate.month == today.month &&
        selectedDate.day == today.day;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          if (onJumpBack21Days != null)
            IconButton(
              icon: const Icon(Icons.skip_previous),
              onPressed: onJumpBack21Days,
              tooltip: l10n.back21Days,
            ),
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: onPreviousDay,
            tooltip: l10n.previousDay,
          ),
          Expanded(
            child: Semantics(
              button: onTapDate != null,
              label: l10n.selectDate,
              child: GestureDetector(
                onTap: onTapDate,
                child: Text(
                  isToday
                      ? '${l10n.today} - ${DateFormat('EEEE d/M/yyyy', locale).format(selectedDate)}'
                      : DateFormat(
                          'EEEE d/M/yyyy',
                          locale,
                        ).format(selectedDate),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              _daysAgoText(today, isEnglish),
              style: TextStyle(
                fontSize: 13,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: onNextDay,
            tooltip: l10n.nextDay,
          ),
          if (onGoToToday != null)
            IconButton(
              icon: const Icon(Icons.today),
              onPressed: onGoToToday,
              tooltip: l10n.goToday,
            ),
        ],
      ),
    );
  }
}
