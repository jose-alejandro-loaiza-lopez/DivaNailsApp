import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'app_database.dart';
import 'database_failure_log.dart';

/// Creates one rolling backup per weekday next to the database file.
class DatabaseBackupService {
  DatabaseBackupService({
    required this.database,
    DateTime Function()? clock,
    DatabaseFailureLog? failureLog,
  }) : _clock = clock ?? DateTime.now,
       _failureLog =
           failureLog ?? DatabaseFailureLog(database: database, clock: clock);

  final AppDatabase database;
  final DateTime Function() _clock;
  final DatabaseFailureLog _failureLog;

  DateTime? _lastFailureAt;
  String? _lastFailureMessage;
  String? _lastFailureOperation;

  DateTime? get lastFailureAt => _lastFailureAt;
  String? get lastFailureMessage => _lastFailureMessage;
  String? get lastFailureOperation => _lastFailureOperation;
  String get failureLogPath => _failureLog.failureLogPath;

  static const Map<int, String> _dayNames = {
    1: 'lunes',
    2: 'martes',
    3: 'miercoles',
    4: 'jueves',
    5: 'viernes',
    6: 'sabado',
    7: 'domingo',
  };

  Future<void> backupIfNewDay() async {
    try {
      final dbPath = database.currentPath;
      final dbDir = Directory(p.dirname(dbPath));
      final backupDir = Directory(p.join(dbDir.path, 'Backups'));
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      final today = _clock();
      final dayOfWeek = today.weekday;
      final dayName = _dayNames[dayOfWeek] ?? 'dia_$dayOfWeek';
      final backupPath = p.join(backupDir.path, 'diva_nails_$dayName.db');

      final backupFile = File(backupPath);
      if (await backupFile.exists()) {
        final stat = await backupFile.stat();
        final difference = today.difference(stat.modified);
        if (difference.inHours < 24) return;
        await backupFile.delete();
      }

      final dbFile = File(dbPath);
      if (!await dbFile.exists()) return;

      try {
        await database.createConsistentCopy(backupPath);
        await database.verifyIntegrity(backupPath);
        _clearFailure();
      } catch (_) {
        if (await backupFile.exists()) {
          await backupFile.delete();
        }
        rethrow;
      }
    } catch (error, stackTrace) {
      await _recordFailure('backupIfNewDay', error, stackTrace);
      debugPrint('Error en backupIfNewDay: $error');
    }
  }

  /// Restores a database file selected by the user.
  ///
  /// The current database is closed, a safety copy is kept next to it, the
  /// selected file is verified and the connection is reopened. If anything
  /// fails, the safety copy is restored automatically.
  Future<void> restoreFromFile(String sourcePath) async {
    try {
      final targetPath = database.currentPath;
      final source = File(sourcePath);
      if (!await source.exists()) {
        throw StateError('La copia seleccionada no existe');
      }
      if (p.equals(source.path, targetPath)) {
        throw StateError(
          'Selecciona una copia distinta a la base de datos actual',
        );
      }

      final safety = File('$targetPath.before_restore.db');
      await database.close();
      try {
        final target = File(targetPath);
        if (await target.exists()) {
          await target.copy(safety.path);
        }
        await source.copy(targetPath);
        await database.verifyIntegrity(targetPath);
        await database.initialize();
        _clearFailure();
      } catch (error) {
        try {
          await database.close();
          if (await safety.exists()) {
            await safety.copy(targetPath);
            await database.initialize();
          }
        } catch (_) {
          // Keep the original error; the safety file remains on disk.
        }
        rethrow;
      }
    } catch (error, stackTrace) {
      await _recordFailure('restoreFromFile', error, stackTrace);
      rethrow;
    }
  }

  Future<void> _recordFailure(
    String operation,
    Object error,
    StackTrace stackTrace,
  ) async {
    _lastFailureAt = _clock();
    _lastFailureMessage = error.toString();
    _lastFailureOperation = operation;
    await _failureLog.record(operation, error, stackTrace);
  }

  void _clearFailure() {
    _lastFailureAt = null;
    _lastFailureMessage = null;
    _lastFailureOperation = null;
  }
}
