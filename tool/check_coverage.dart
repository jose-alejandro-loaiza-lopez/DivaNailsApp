import 'dart:io';

void main(List<String> args) {
  final threshold = double.tryParse(args.isEmpty ? '50' : args.first) ?? 50;
  final file = File('coverage/lcov.info');
  if (!file.existsSync()) {
    stderr.writeln('coverage/lcov.info no existe');
    exitCode = 1;
    return;
  }

  var found = 0;
  var hit = 0;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('LF:')) found += int.tryParse(line.substring(3)) ?? 0;
    if (line.startsWith('LH:')) hit += int.tryParse(line.substring(3)) ?? 0;
  }

  final percent = found == 0 ? 0.0 : hit * 100 / found;
  stdout.writeln(
    'Cobertura de líneas: ${percent.toStringAsFixed(2)}% '
    '($hit/$found), mínimo requerido: ${threshold.toStringAsFixed(2)}%',
  );
  if (percent < threshold) exitCode = 1;
}
