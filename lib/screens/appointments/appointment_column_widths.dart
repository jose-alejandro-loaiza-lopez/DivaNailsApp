import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'appointment_layout.dart';

/// Owns the resizable column widths of the appointment table.
///
/// Keeping this state in a dedicated object removes layout persistence and
/// drag arithmetic from the screen widget.
class AppointmentColumnWidths {
  final ValueNotifier<double> hora = ValueNotifier(87);
  final ValueNotifier<double> cliente = ValueNotifier(131);
  final ValueNotifier<double> telefono = ValueNotifier(105);
  final ValueNotifier<double> servicios = ValueNotifier(355);
  final ValueNotifier<double> manicurista = ValueNotifier(107);
  final ValueNotifier<double> descripcion = ValueNotifier(197);
  final ValueNotifier<double> adicional = ValueNotifier(90);
  final ValueNotifier<double> pago = ValueNotifier(295);
  final ValueNotifier<double> total = ValueNotifier(79);

  static const List<double> columnMins = [
    87.0,
    74.0,
    105.0,
    87.0,
    107.0,
    106.0,
    90.0,
    82.0,
    76.0,
  ];

  static const Map<String, String> _preferenceKeys = {
    'hora': 'horaW',
    'cliente': 'clienteW',
    'telefono': 'telW',
    'servicios': 'serviciosW',
    'manicurista': 'manW',
    'descripcion': 'descW',
    'adicional': 'adicW',
    'pago': 'pagoW',
    'total': 'totalW',
  };

  double viewportWidth = 0;

  List<ValueNotifier<double>> get _notifiers => [
    hora,
    cliente,
    telefono,
    servicios,
    manicurista,
    descripcion,
    adicional,
    pago,
    total,
  ];

  double get totalWidth =>
      _notifiers.fold<double>(0, (sum, notifier) => sum + notifier.value) +
      appointmentDeleteWidth +
      9 * appointmentDividerWidth;

  void recalculateMinimums() {
    for (var i = 0; i < _notifiers.length; i++) {
      _notifiers[i].value = max(_notifiers[i].value, columnMins[i]);
    }
  }

  Future<void> loadFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    hora.value = prefs.getDouble(_preferenceKeys['hora']!) ?? hora.value;
    cliente.value =
        prefs.getDouble(_preferenceKeys['cliente']!) ?? cliente.value;
    telefono.value =
        prefs.getDouble(_preferenceKeys['telefono']!) ?? telefono.value;
    servicios.value =
        prefs.getDouble(_preferenceKeys['servicios']!) ?? servicios.value;
    descripcion.value =
        prefs.getDouble(_preferenceKeys['descripcion']!) ?? descripcion.value;
    manicurista.value =
        prefs.getDouble(_preferenceKeys['manicurista']!) ?? manicurista.value;
    adicional.value =
        prefs.getDouble(_preferenceKeys['adicional']!) ?? adicional.value;
    pago.value = prefs.getDouble(_preferenceKeys['pago']!) ?? pago.value;
    total.value = prefs.getDouble(_preferenceKeys['total']!) ?? total.value;
  }

  Future<void> saveToPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_preferenceKeys['hora']!, hora.value);
    await prefs.setDouble(_preferenceKeys['cliente']!, cliente.value);
    await prefs.setDouble(_preferenceKeys['telefono']!, telefono.value);
    await prefs.setDouble(_preferenceKeys['servicios']!, servicios.value);
    await prefs.setDouble(_preferenceKeys['descripcion']!, descripcion.value);
    await prefs.setDouble(_preferenceKeys['manicurista']!, manicurista.value);
    await prefs.setDouble(_preferenceKeys['adicional']!, adicional.value);
    await prefs.setDouble(_preferenceKeys['pago']!, pago.value);
    await prefs.setDouble(_preferenceKeys['total']!, total.value);
  }

  static Future<void> clearSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in _preferenceKeys.values) {
      await prefs.remove(key);
    }
  }

  void onDividerDrag(int columnIndex, double delta) {
    final values = _notifiers.map((notifier) => notifier.value).toList();

    if (columnIndex == 8) {
      values[8] = max(columnMins[8], values[8] + delta);
      final newTotal =
          _sum(values) + appointmentDeleteWidth + 9 * appointmentDividerWidth;
      if (newTotal < viewportWidth) {
        values[8] = max(columnMins[8], values[8] + (viewportWidth - newTotal));
      }
    } else {
      values[columnIndex] = max(
        columnMins[columnIndex],
        values[columnIndex] + delta,
      );
      if (columnIndex < 8) {
        values[columnIndex + 1] = max(
          columnMins[columnIndex + 1],
          values[columnIndex + 1] - delta,
        );
      }
      final newTotal =
          _sum(values) + appointmentDeleteWidth + 9 * appointmentDividerWidth;
      if (newTotal < viewportWidth) {
        final fix = viewportWidth - newTotal;
        values[columnIndex + 1] = max(
          columnMins[columnIndex + 1],
          values[columnIndex + 1] + fix,
        );
      }
    }

    for (var i = 0; i < _notifiers.length; i++) {
      _notifiers[i].value = values[i];
    }
  }

  static double _sum(List<double> values) =>
      values.fold<double>(0, (sum, value) => sum + value);

  void dispose() {
    for (final notifier in _notifiers) {
      notifier.dispose();
    }
  }
}
