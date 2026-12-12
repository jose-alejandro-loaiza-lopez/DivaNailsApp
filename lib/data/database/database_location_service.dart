import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_database.dart';

/// Reads and changes the folder where the database lives.
///
/// Moving the database keeps the existing file and never recreates the schema.
class DatabaseLocationService {
  DatabaseLocationService({required this.database});

  final AppDatabase database;

  static const _customDirectoryKey = 'customDbDir';

  Future<String> customDirectory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_customDirectoryKey) ?? '';
  }

  Future<String> defaultDirectory() async {
    final directory = await getApplicationSupportDirectory();
    return directory.path;
  }

  /// Prepares a directory change. An existing database in the target folder
  /// is reused as-is; otherwise the current file is copied there.
  ///
  /// The application must be restarted for the change to take effect.
  Future<void> prepareMigration(String newDirectory) async {
    final prefs = await SharedPreferences.getInstance();

    if (newDirectory.isEmpty) {
      await prefs.remove(_customDirectoryKey);
      return;
    }

    final newPath = p.join(newDirectory, database.fileName);
    final directory = Directory(newDirectory);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    if (!await File(newPath).exists()) {
      final oldPath = database.currentPath;
      if (await File(oldPath).exists()) {
        await database.createConsistentCopy(newPath);
        await database.verifyIntegrity(newPath);
      }
    }

    await prefs.setString(_customDirectoryKey, newDirectory);
  }
}
