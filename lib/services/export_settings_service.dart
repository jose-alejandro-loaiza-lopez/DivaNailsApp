import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists the folder used by CSV exports.
class ExportSettingsService {
  ExportSettingsService._();

  static final ExportSettingsService instance = ExportSettingsService._();

  static const _exportPathKey = 'exportPath';
  String _exportPath = '';

  String get exportPath => _exportPath;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _exportPath = prefs.getString(_exportPathKey) ?? '';
  }

  String get effectiveExportPath {
    if (_exportPath.isNotEmpty) return _exportPath;
    final home = Platform.environment['USERPROFILE'] ?? '.';
    final path = '$home\\Desktop\\DivaNails';
    final directory = Directory(path);
    if (!directory.existsSync()) directory.createSync(recursive: true);
    return directory.path;
  }

  Future<void> setExportPath(String path) async {
    final clean = path.trim().replaceAll('"', '');
    _exportPath = clean;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_exportPathKey, clean);
  }
}
