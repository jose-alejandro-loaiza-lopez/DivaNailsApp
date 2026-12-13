import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/services/iso_week.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/time_config.dart';
import '../../widgets/smooth_scroll.dart';

/// Shows a year/week grid and returns the selected ISO week.
Future<IsoWeek?> showWeekPickerDialog({
  required BuildContext context,
  required int year,
  required int week,
  DateTime? today,
}) {
  return showDialog<IsoWeek>(
    context: context,
    builder: (ctx) => _WeekPickerDialog(
      initialYear: year,
      initialWeek: week,
      today: today ?? TimeConfig.today(),
    ),
  );
}

class _WeekPickerDialog extends StatefulWidget {
  const _WeekPickerDialog({
    required this.initialYear,
    required this.initialWeek,
    required this.today,
  });

  final int initialYear;
  final int initialWeek;
  final DateTime today;

  @override
  State<_WeekPickerDialog> createState() => _WeekPickerDialogState();
}

class _WeekPickerDialogState extends State<_WeekPickerDialog> {
  late int _year;
  final _scrollCtrl = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear;
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context);
    final weeks = <IsoWeek>[];
    final maxWeeks = isoWeeksInYear(_year);
    for (var week = 1; week <= maxWeeks; week++) {
      weeks.add(IsoWeek(week: week, year: _year));
    }
    final currentWeek = isoWeekOf(widget.today);
    final selectedIndex = weeks.indexWhere(
      (candidate) =>
          candidate.week == widget.initialWeek && _year == widget.initialYear,
    );

    return AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(
              l10n.selectWeekTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 22),
            onPressed: () => setState(() => _year--),
          ),
          Text(
            '$_year',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, size: 22),
            onPressed: () => setState(() => _year++),
          ),
        ],
      ),
      content: SizedBox(
        width: 800,
        height: 480,
        child: GridView.builder(
          controller: _scrollCtrl,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.5,
          ),
          itemCount: weeks.length,
          itemBuilder: (context, index) {
            final candidate = weeks[index];
            final start = mondayOfIsoWeek(_year, candidate.week);
            final end = start.add(const Duration(days: 6));
            final isSelected = index == selectedIndex;
            final isCurrent =
                candidate.week == currentWeek.week &&
                start.year == widget.today.year;
            Color? background;
            if (isSelected) {
              background = Theme.of(context).colorScheme.primaryContainer;
            } else if (isCurrent) {
              background = Theme.of(context).colorScheme.tertiaryContainer;
            }
            return Material(
              color: background,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.pop(context, candidate),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${l10n.weekShort} ${candidate.week}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: (isSelected || isCurrent)
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      Text(
                        '${DateFormat('d/M', locale).format(start)} – '
                        '${DateFormat('d/M', locale).format(end)}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
      ],
    );
  }
}
