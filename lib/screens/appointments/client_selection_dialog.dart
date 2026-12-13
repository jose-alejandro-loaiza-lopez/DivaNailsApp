import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

import '../../domain/entities/client.dart';
import '../../widgets/smooth_scroll.dart';

class ClientSelectionDialog extends StatefulWidget {
  final List<Client> clients;
  final Map<int, int> appointmentCounts;
  const ClientSelectionDialog({
    super.key,
    required this.clients,
    this.appointmentCounts = const {},
  });

  @override
  State<ClientSelectionDialog> createState() => _ClientSelectionDialogState();
}

class _ClientSelectionDialogState extends State<ClientSelectionDialog> {
  String _search = '';
  late List<Client> _filtered;
  final _scrollCtrl = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.clients;
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    setState(() {
      _search = v;
      _filtered = widget.clients.where((c) {
        final q = _search.toLowerCase();
        return c.name.toLowerCase().contains(q) ||
            c.lastName.toLowerCase().contains(q) ||
            c.phone.contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.selectClientTitle),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: l10n.hintSearchClients,
                isDense: true,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _onSearch,
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                controller: _scrollCtrl,
                shrinkWrap: true,
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final c = _filtered[index];
                  final count = widget.appointmentCounts[c.id] ?? 0;
                  final birth = c.birthDisplay;
                  final subtitle = <String>[
                    c.phone.isEmpty ? l10n.noPhone : c.phone,
                  ];
                  if (birth.isNotEmpty) {
                    subtitle.add(l10n.clientBirthdayShort(birth));
                  }
                  subtitle.add(l10n.appointmentCount(count));
                  return ListTile(
                    dense: true,
                    title: Text(c.fullName),
                    subtitle: Text(subtitle.join(' • ')),
                    onTap: () => Navigator.pop(context, c),
                  );
                },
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
      ],
    );
  }
}
