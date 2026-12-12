import 'dart:io';

import 'package:path/path.dart' as p;

import 'app_database.dart';

/// Appends operational failures to a persistent log file next to the database.
class DatabaseFailureLog {
  DatabaseFailureLog({
    required this.database,
    DateTime Function()? clock,
    String? pathOverride,
  }) : _clock = clock ?? DateTime.now,
       _pathOverride = pathOverride;

  final AppDatabase database;
  final DateTime Function() _clock;
  final String? _pathOverride;

  String get failureLogPath {
    final override = _pathOverride;
    if (override != null) return override;
    final databasePath = database.currentPath;
    if (databasePath.isEmpty) return '';
    return p.join(p.dirname(databasePath), 'logs', 'errors.log');
  }

  Future<void> record(
    String operation,
    Object error, [
    StackTrace? stackTrace,
  ]) async {
    try {
      final path = failureLogPath;
      if (path.isEmpty) return;
      final file = File(path);
      await file.parent.create(recursive: true);
      final buffer = StringBuffer()
        ..writeln('==== ${_clock().toIso8601String()} ====')
        ..writeln('operation: $operation')
        ..writeln('error: $error');
      if (stackTrace != null) {
        buffer.writeln('stack:');
        buffer.writeln(stackTrace);
      }
      await file.writeAsString(buffer.toString(), mode: FileMode.append);
    } catch (_) {
      // Logging must never break the application.
    }
  }
}
