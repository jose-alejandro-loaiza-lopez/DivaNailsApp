import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Central error log for the desktop application.
///
/// Errors that reach the UI, the Flutter framework or the platform dispatcher
/// are appended to `logs/errors.log` next to the database. Logging is
/// best-effort: a failure to write must never break the application.
class AppLogger {
  AppLogger._();

  static final AppLogger instance = AppLogger._();

  static const _fileName = 'errors.log';

  String? _pathOverride;
  Future<String>? _pathFuture;
  Future<void> _pending = Future<void>.value();

  /// Overrides the destination file. Intended for tests.
  @visibleForTesting
  void overridePath(String path) {
    _pathOverride = path;
    _pathFuture = Future<String>.value(path);
  }

  Future<String> logFilePath() {
    final override = _pathOverride;
    if (override != null) return Future<String>.value(override);
    return _pathFuture ??= _resolvePath();
  }

  Future<String> _resolvePath() async {
    try {
      final directory = await getApplicationSupportDirectory();
      return p.join(directory.path, 'logs', _fileName);
    } catch (_) {
      final base =
          Platform.environment['APPDATA'] ??
          Platform.environment['USERPROFILE'] ??
          Directory.systemTemp.path;
      return p.join(base, 'DivaNails', 'logs', _fileName);
    }
  }

  /// Writes [error] to the log. Stack traces are included when available.
  Future<void> log(
    String operation,
    Object error, [
    StackTrace? stackTrace,
  ]) async {
    // Widget tests should not touch the real log file unless they opt in.
    if (_pathOverride == null &&
        Platform.environment['FLUTTER_TEST'] == 'true') {
      return;
    }
    _pending = _pending.then((_) async {
      try {
        final path = await logFilePath();
        final file = File(path);
        await file.parent.create(recursive: true);
        final buffer = StringBuffer()
          ..writeln('==== ${DateTime.now().toIso8601String()} ====')
          ..writeln('operation: $operation')
          ..writeln('error: $error');
        if (stackTrace != null) {
          buffer
            ..writeln('stack:')
            ..writeln(stackTrace);
        }
        await file.writeAsString(
          buffer.toString(),
          mode: FileMode.append,
          flush: true,
        );
      } catch (_) {
        // Logging must never break the application.
      }
    });
    await _pending;
  }

  /// Opens the log file in Explorer, falling back to its folder.
  Future<void> openLog() async {
    final path = await logFilePath();
    final file = File(path);
    try {
      if (await file.exists()) {
        await Process.run('explorer.exe', ['/select,', file.path]);
      } else {
        await Process.run('explorer.exe', [file.parent.path]);
      }
    } catch (_) {
      // Opening the log is a convenience; ignore platform failures.
    }
  }
}
