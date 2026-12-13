import 'dart:io';

import 'package:diva_nails/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('diva_logger_');
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test(
    'appends the operation, error and stack trace to the log file',
    () async {
      final path = p.join(temp.path, 'logs', 'errors.log');
      AppLogger.instance.overridePath(path);

      await AppLogger.instance.log(
        'save-appointment',
        StateError('boom'),
        StackTrace.fromString('trace-line'),
      );
      await AppLogger.instance.log('second-error', 'plain failure');

      final content = await File(path).readAsString();
      expect(content, contains('operation: save-appointment'));
      expect(content, contains('Bad state: boom'));
      expect(content, contains('trace-line'));
      expect(content, contains('operation: second-error'));
      expect(await AppLogger.instance.logFilePath(), path);
    },
  );

  test('creates the log folder and file before opening it', () async {
    final path = p.join(temp.path, 'logs', 'errors.log');
    AppLogger.instance.overridePath(path);
    expect(await File(path).exists(), isFalse);

    final file = await AppLogger.instance.ensureLogFile();

    expect(file.path, path);
    expect(await File(path).exists(), isTrue);
  });
}
