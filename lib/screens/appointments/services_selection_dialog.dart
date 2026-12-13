import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

import '../../domain/entities/service.dart';
import '../../utils/formatters.dart';
import '../../widgets/smooth_scroll.dart';

class ServicesSelectionDialog extends StatefulWidget {
  final List<Service> services;
  final List<int> selectedIds;
  const ServicesSelectionDialog({
    super.key,
    required this.services,
    required this.selectedIds,
  });

  @override
  State<ServicesSelectionDialog> createState() =>
      _ServicesSelectionDialogState();
}

class _ServicesSelectionDialogState extends State<ServicesSelectionDialog> {
  late List<int> _selected;
  String _search = '';
  late List<Service> _filtered;
  final _scrollCtrl = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.selectedIds);
    _filtered = widget.services;
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    setState(() {
      _search = v;
      final q = _search.toLowerCase();
      _filtered = widget.services
          .where((s) => s.name.toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.selectServicesTitle),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: l10n.searchServiceHint,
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
                  final svc = _filtered[index];
                  final isSelected = _selected.contains(svc.id);
                  return CheckboxListTile(
                    title: Text(svc.name),
                    subtitle: Text('\$${formatPrice(svc.price)}'),
                    value: isSelected,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _selected.add(svc.id!);
                        } else {
                          _selected.remove(svc.id);
                        }
                      });
                    },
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
        FilledButton(
          onPressed: () => Navigator.pop(context, _selected.toSet().toList()),
          child: Text(l10n.commonAccept),
        ),
      ],
    );
  }
}
