import 'package:diva_nails/screens/appointments/appointment_column_widths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default payment and total widths move two pixels', () {
    final widths = AppointmentColumnWidths();
    addTearDown(widths.dispose);

    expect(widths.pago.value, 295);
    expect(widths.total.value, 79);
  });

  test('manicurist/description divider follows the mouse direction', () {
    final widths = AppointmentColumnWidths();
    addTearDown(widths.dispose);
    widths.viewportWidth = widths.totalWidth;
    final totalBefore = widths.totalWidth;

    widths.onDividerDrag(4, 20);

    expect(widths.manicurista.value, 127);
    expect(widths.descripcion.value, 177);
    expect(widths.adicional.value, 90);
    expect(widths.totalWidth, totalBefore);
  });

  test('description/additional divider only resizes its two columns', () {
    final widths = AppointmentColumnWidths();
    addTearDown(widths.dispose);
    widths.adicional.value = 120;
    widths.viewportWidth = widths.totalWidth;
    final totalBefore = widths.totalWidth;

    widths.onDividerDrag(5, 15);

    expect(widths.manicurista.value, 107);
    expect(widths.descripcion.value, 212);
    expect(widths.adicional.value, 105);
    expect(widths.totalWidth, totalBefore);
  });

  test('earlier dividers keep the same left/right behavior', () {
    final widths = AppointmentColumnWidths();
    addTearDown(widths.dispose);
    widths.viewportWidth = widths.totalWidth;

    widths.onDividerDrag(0, 10);

    expect(widths.hora.value, 97);
    expect(widths.cliente.value, 121);
  });
}
