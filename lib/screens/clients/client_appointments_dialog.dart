import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';

import '../../domain/entities/appointment.dart';
import '../../domain/entities/client.dart';
import '../../services/app_data.dart';
import '../../services/time_config.dart';
import '../../widgets/smooth_scroll.dart';

class ClientAppointmentsDialog extends StatefulWidget {
  final Client client;
  final List<Appointment> appointments;
  final AppData? appData;

  const ClientAppointmentsDialog({
    super.key,
    required this.client,
    required this.appointments,
    this.appData,
  });

  @override
  State<ClientAppointmentsDialog> createState() =>
      _ClientAppointmentsDialogState();
}

class _ClientAppointmentsDialogState extends State<ClientAppointmentsDialog> {
  late final SmoothScrollController _scrollCtrl;
  late final List<Appointment> _ordered;

  @override
  void initState() {
    super.initState();
    _scrollCtrl = SmoothScrollController();
    _ordered = widget.appointments.reversed.toList();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _daysAgoText(DateTime date, bool english) {
    final today = TimeConfig.today();
    final difference = today.difference(date).inDays;
    if (difference == 0) return english ? 'Today' : 'Hoy';
    if (difference == 1) return english ? 'Yesterday' : 'Ayer';
    return english ? '$difference days ago' : 'Hace $difference días';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final english = Localizations.localeOf(context).languageCode == 'en';
    return AlertDialog(
      title: Text(l10n.clientAppointmentsTitle(widget.client.fullName)),
      content: SizedBox(
        width: 450,
        height: 400,
        child: widget.appointments.isEmpty
            ? Center(
                child: Text(
                  l10n.noAppointments,
                  style: TextStyle(color: theme.hintColor),
                ),
              )
            : ListView.builder(
                controller: _scrollCtrl,
                itemCount: _ordered.length,
                itemBuilder: (context, index) {
                  final appointment = _ordered[index];
                  final dateText = DateFormat(
                    'd/M/yyyy',
                    Localizations.localeOf(context).languageCode,
                  ).format(appointment.date);
                  final servicesText = appointment.serviceEntries
                      .map(
                        (entry) => entry.name.isNotEmpty
                            ? entry.name
                            : l10n.headerServices,
                      )
                      .join(', ');
                  final daysAgo = _daysAgoText(appointment.date, english);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      title: Text(
                        dateText,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        servicesText.isNotEmpty
                            ? servicesText
                            : l10n.noServices,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            daysAgo,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.hintColor,
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        (widget.appData ?? AppData.instance)
                            .requestNavigateToDate(appointment.date);
                      },
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
