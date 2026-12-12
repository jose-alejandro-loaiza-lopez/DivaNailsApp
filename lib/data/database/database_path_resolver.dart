import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Resolves the absolute path of the SQLite database file.
abstract interface class DatabasePathResolver {
  Future<String> resolve(String fileName);
}

/// Production resolver: honours the user-configured directory and falls back
/// to the application support directory.
class DefaultDatabasePathResolver implements DatabasePathResolver {
  const DefaultDatabasePathResolver();

  static const _customDirectoryKey = 'customDbDir';

  @override
  Future<String> resolve(String fileName) async {
    final prefs = await SharedPreferences.getInstance();
    final customDir = prefs.getString(_customDirectoryKey) ?? '';
    if (customDir.isNotEmpty) {
      final directory = Directory(customDir);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      return p.join(customDir, fileName);
    }
    final appDir = await getApplicationSupportDirectory();
    return p.join(appDir.path, fileName);
  }
}

/// Resolver used by tests or by callers that already know the full path.
class StaticDatabasePathResolver implements DatabasePathResolver {
  const StaticDatabasePathResolver(this.path);

  final String path;

  @override
  Future<String> resolve(String fileName) async => path;
}
