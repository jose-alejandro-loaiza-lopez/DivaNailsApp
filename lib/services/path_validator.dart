import 'dart:io';

/// Validates that a folder can be created and written to.
class PathValidator {
  const PathValidator._();

  static Future<String?> validateWritableDirectory(String path) async {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;
    final directory = Directory(trimmed);
    try {
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      final probe = File(
        '${directory.path}${Platform.pathSeparator}.diva_write_test',
      );
      await probe.writeAsString('ok');
      await probe.delete();
      return null;
    } catch (_) {
      return 'La carpeta no existe o no tiene permisos de escritura';
    }
  }
}
