import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/services/client_birthday.dart';
import '../../l10n/generated/app_localizations.dart';

class BirthdayDialog extends StatefulWidget {
  final int? day;
  final int? month;

  const BirthdayDialog({super.key, this.day, this.month});

  @override
  State<BirthdayDialog> createState() => _BirthdayDialogState();
}

class _BirthdayDialogState extends State<BirthdayDialog> {
  late int? _day;
  late int? _month;

  @override
  void initState() {
    super.initState();
    _day = widget.day;
    _month = widget.month;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final months = List.generate(12, (index) {
      final name = DateFormat(
        'MMMM',
        locale,
      ).format(DateTime(2000, index + 1, 1));
      return name[0].toUpperCase() + name.substring(1);
    });
    final bothSelected = _day != null && _month != null;
    final valid = bothSelected && isValidBirthday(_day, _month);

    return AlertDialog(
      title: Text(l10n.birthdayTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 80,
                child: DropdownButtonFormField<int>(
                  initialValue: _day,
                  decoration: InputDecoration(
                    labelText: l10n.birthdayDay,
                    isDense: true,
                  ),
                  items: List.generate(31, (index) => index + 1)
                      .map(
                        (day) =>
                            DropdownMenuItem(value: day, child: Text('$day')),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _day = value),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _month,
                  decoration: InputDecoration(
                    labelText: l10n.birthdayMonth,
                    isDense: true,
                  ),
                  items: List.generate(12, (index) => index + 1)
                      .map(
                        (month) => DropdownMenuItem(
                          value: month,
                          child: Text(months[month - 1]),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _month = value),
                ),
              ),
            ],
          ),
          if (bothSelected && !valid)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                l10n.birthdayInvalid,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, -1),
          child: Text(l10n.commonNoBirthday),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(context, _month! * 100 + _day!)
              : null,
          child: Text(l10n.commonAccept),
        ),
      ],
    );
  }
}
