import 'package:flutter/material.dart';

import '../../domain/services/client_birthday.dart';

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
    const months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    final bothSelected = _day != null && _month != null;
    final valid = bothSelected && isValidBirthday(_day, _month);

    return AlertDialog(
      title: const Text('Cumpleaños'),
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
                  decoration: const InputDecoration(
                    labelText: 'Día',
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
                  decoration: const InputDecoration(
                    labelText: 'Mes',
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
                'La fecha seleccionada no existe en el calendario.',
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
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, -1),
          child: const Text('Sin cumpleaños'),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(context, _month! * 100 + _day!)
              : null,
          child: const Text('Aceptar'),
        ),
      ],
    );
  }
}
