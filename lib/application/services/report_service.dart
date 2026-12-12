import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/appointment.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/manicurist.dart';
import '../../domain/entities/service.dart';
import '../../utils/formatters.dart';

/// Builds the semicolon-separated report consumed by Excel.
///
/// Pure function: no file system access, which makes it easy to unit test.
class AppointmentsCsvBuilder {
  const AppointmentsCsvBuilder();

  String build({
    required Iterable<Appointment> appointments,
    required Iterable<Service> services,
    required Iterable<Manicurist> manicurists,
    required Iterable<Client> clients,
    String? header,
  }) {
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(
      header ??
          'Fecha;Hora;Cliente;Teléfono;Servicios;Manicurista;Descripción;'
              'Adicional;Pago;Total',
    );

    final sorted = List<Appointment>.from(appointments)
      ..sort((a, b) {
        final dateComparison = a.date.compareTo(b.date);
        if (dateComparison != 0) return dateComparison;
        final aHasTime = a.time.isNotEmpty;
        final bHasTime = b.time.isNotEmpty;
        if (aHasTime != bHasTime) return aHasTime ? -1 : 1;
        return a.time.compareTo(b.time);
      });

    for (final appointment in sorted) {
      final servicesText = appointment.serviceEntries
          .map((entry) {
            final service = services
                .where((candidate) => candidate.id == entry.serviceId)
                .firstOrNull;
            final name =
                service?.name ?? (entry.name.isNotEmpty ? entry.name : '?');
            return '$name (\$${formatPrice(entry.price)})';
          })
          .join(', ');

      final manicurist = appointment.manicuristId != null
          ? (manicurists
                    .where(
                      (candidate) => candidate.id == appointment.manicuristId,
                    )
                    .firstOrNull
                    ?.name ??
                appointment.manicuristName)
          : appointment.manicuristName;

      final phone = appointment.clientId != null
          ? (clients
                    .where((candidate) => candidate.id == appointment.clientId)
                    .firstOrNull
                    ?.phone ??
                appointment.clientPhone)
          : appointment.clientPhone;

      final total = appointment.grandTotal;
      final paid = appointment.paymentsTotal;
      String paymentText;
      if (appointment.payments.isEmpty) {
        paymentText = '--';
      } else {
        paymentText = appointment.payments
            .map(
              (payment) =>
                  '${payment.displayMethod} (\$${formatPriceWithDots(payment.amount)})',
            )
            .join(' + ');
        final difference = total - paid;
        if (difference.abs() > 0.01) {
          paymentText += ' | Diferencia: \$${formatPriceWithDots(difference)}';
        }
      }

      final dateText = DateFormat('d/M/yyyy', 'es').format(appointment.date);
      final fields = [
        dateText,
        appointment.time,
        appointment.clientName,
        phone,
        servicesText,
        manicurist,
        appointment.descripcion,
        '\$${formatPriceWithDots(appointment.adicional)}',
        paymentText,
        '\$${formatPriceWithDots(total)}',
      ];
      buffer.writeln(fields.map(_csvField).join(';'));
    }

    return buffer.toString();
  }
}

/// Escapes a field for a semicolon-separated CSV and prevents spreadsheet
/// formula injection without changing blank values.
String _csvField(Object? value) {
  var text = value?.toString() ?? '';
  if (text != '--' && RegExp(r'^[=+\-@]').hasMatch(text)) {
    text = "'$text";
  }
  final needsQuotes =
      text.contains(';') ||
      text.contains('"') ||
      text.contains('\n') ||
      text.contains('\r');
  if (!needsQuotes) return text;
  return '"${text.replaceAll('"', '""')}"';
}

/// Writes the CSV into the configured export directory.
class ReportService {
  ReportService({AppointmentsCsvBuilder? builder, DateTime Function()? clock})
    : _builder = builder ?? const AppointmentsCsvBuilder(),
      _clock = clock ?? DateTime.now;

  final AppointmentsCsvBuilder _builder;
  final DateTime Function() _clock;

  Future<File> exportCsv({
    required String directory,
    required DateTime from,
    required DateTime to,
    required Iterable<Appointment> appointments,
    required Iterable<Service> services,
    required Iterable<Manicurist> manicurists,
    required Iterable<Client> clients,
    String? header,
  }) async {
    final dir = Directory(directory);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final csv = _builder.build(
      appointments: appointments,
      services: services,
      manicurists: manicurists,
      clients: clients,
      header: header,
    );

    final now = _clock();
    final timestamp = DateFormat('yyyyMMdd_HHmmss', 'es').format(now);
    final fromKey = DateFormat('yyyyMMdd', 'es').format(from);
    final toKey = DateFormat('yyyyMMdd', 'es').format(to);
    final file = File(
      p.join(dir.path, 'DivaNails_$fromKey-${toKey}_$timestamp.csv'),
    );
    await file.writeAsString(csv);
    return file;
  }
}
