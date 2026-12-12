import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/appointment.dart';
import '../../domain/entities/client.dart';
import '../../services/app_data.dart';
import '../../services/time_config.dart';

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
  late final ScrollController _scrollCtrl;
  late final List<Appointment> _ordered;

  @override
  void initState() {
    super.initState();
    _scrollCtrl = ScrollController();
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

  String _daysAgoText(DateTime date) {
    final today = TimeConfig.today();
    final difference = today.difference(date).inDays;
    if (difference == 0) return 'Hoy';
    if (difference == 1) return 'Ayer';
    return 'Hace $difference días';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text('Citas de ${widget.client.fullName}'),
      content: SizedBox(
        width: 450,
        height: 400,
        child: widget.appointments.isEmpty
            ? Center(
                child: Text(
                  'Sin citas registradas',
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
                    'es',
                  ).format(appointment.date);
                  final servicesText = appointment.serviceEntries
                      .map(
                        (entry) =>
                            entry.name.isNotEmpty ? entry.name : 'Servicio',
                      )
                      .join(', ');
                  final daysAgo = _daysAgoText(appointment.date);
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
                            : 'Sin servicios',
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
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}
