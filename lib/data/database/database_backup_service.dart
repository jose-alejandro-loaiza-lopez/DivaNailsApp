import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'app_database.dart';

/// Creates one rolling backup per weekday next to the database file.
class DatabaseBackupService {
  DatabaseBackupService({required this.database, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase database;
  final DateTime Function() _clock;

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
      }

      final dbFile = File(dbPath);
      if (await dbFile.exists()) {
        await dbFile.copy(backupPath);
      }
    } catch (error) {
      debugPrint('Error en backupIfNewDay: $error');
    }
  }
}
