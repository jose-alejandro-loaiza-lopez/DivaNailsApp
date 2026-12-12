import 'dart:io';

import 'package:diva_nails/services/path_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts a writable directory and rejects a file path', () async {
    final directory = await Directory.systemTemp.createTemp('diva_path_');
    addTearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    expect(
      await PathValidator.validateWritableDirectory(directory.path),
      isNull,
    );

    final file = File('${directory.path}/archivo.txt');
    await file.writeAsString('x');
    expect(await PathValidator.validateWritableDirectory(file.path), isNotNull);
  });
}
