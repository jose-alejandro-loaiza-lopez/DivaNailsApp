import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:restart_app/restart_app.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../application/app_container.dart';
import '../data/database/database_backup_service.dart';
import '../data/database/database_integrity_service.dart';
import '../data/database/database_location_service.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/export_settings_service.dart';
import '../services/locale_service.dart';
import '../services/path_validator.dart';
import '../services/theme_service.dart';
import '../services/app_data.dart';
import 'appointments/appointment_column_widths.dart';
import '../utils/error_handler.dart';

class SettingsScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const SettingsScreen({super.key, this.container, this.appData});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _defaultDbDir = '';
  String _appVersion = '';
  late final AppData _appData;
  late final DatabaseLocationService _location;
  late final DatabaseBackupService _backup;
  late final DatabaseIntegrityService _integrity;
  final _dbDirCtrl = TextEditingController();
  final _exportCtrl = TextEditingController();
  final _konamiBuffer = <LogicalKeyboardKey>[];
  final _focusNode = FocusNode();

  static const _konamiCode = [
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  ];

  @override
  void initState() {
    super.initState();
    final container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _location = container.databaseLocation;
    _backup = container.backup;
    _integrity = container.integrity;
    _loadSettings();
    _exportCtrl.text = ExportSettingsService.instance.exportPath;
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _appVersion = '${info.version}+${info.buildNumber}');
    }
  }

  @override
  void dispose() {
    _dbDirCtrl.dispose();
    _exportCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final customDir = await _location.customDirectory();
    _dbDirCtrl.text = customDir;
    final appDir = await _location.defaultDirectory();
    if (mounted) {
      setState(() {
        _defaultDbDir = appDir;
      });
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;
    if (!_konamiCode.contains(key)) {
      _konamiBuffer.clear();
      return;
    }
    _konamiBuffer.add(key);
    final len = _konamiBuffer.length;
    if (len > _konamiCode.length) {
      _konamiBuffer.removeAt(0);
    }
    if (_konamiBuffer.length == _konamiCode.length) {
      bool match = true;
      for (int i = 0; i < _konamiCode.length; i++) {
        if (_konamiBuffer[i] != _konamiCode[i]) {
          match = false;
          break;
        }
      }
      if (match) {
        _konamiBuffer.clear();
        _toggleDevMode();
      }
    }
  }

  void _toggleDevMode() {
    _appData.toggleDevMode();
    if (_appData.devMode) {
      ErrorHandler.showMessage('Modo desarrollador activado');
    } else {
      ErrorHandler.showMessage('Modo desarrollador desactivado', isError: true);
    }
  }

  Future<void> _browseDbDir() async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir != null) {
      _dbDirCtrl.text = dir;
    }
  }

  Future<void> _applyDbDir() async {
    final newDir = _dbDirCtrl.text.trim();
    if (newDir.isNotEmpty && !Directory(newDir).existsSync()) {
      ErrorHandler.showMessage('La ruta no existe');
      return;
    }
    if (newDir.isNotEmpty) {
      final validation = await PathValidator.validateWritableDirectory(newDir);
      if (validation != null) {
        ErrorHandler.showMessage(validation, isError: true);
        return;
      }
    }
    if (!mounted) return;
    final isReset = newDir.isEmpty;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar ruta de base de datos'),
        content: Text(
          isReset
              ? 'Se usará la ruta por defecto. La aplicación se reiniciará para aplicar los cambios. ¿Desea continuar?'
              : 'La aplicación se reiniciará para aplicar los cambios. ¿Desea continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _location.prepareMigration(newDir);
    if (mounted) Restart.restartApp();
  }

  Future<void> _resetColumnWidths() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restablecer anchos'),
        content: const Text(
          'Se borrarán los anchos guardados y se usarán los valores predeterminados. ¿Desea continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AppointmentColumnWidths.clearSavedPreferences();
    if (mounted) Restart.restartApp();
  }

  Future<void> _restoreBackup() async {
    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: 'Seleccionar copia de seguridad',
      type: FileType.custom,
      allowedExtensions: ['db'],
    );
    final path = picked?.files.single.path;
    if (path == null) return;
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar copia de seguridad'),
        content: const Text(
          'La base de datos actual se reemplazará por la copia seleccionada. '
          'Se guardará una copia de seguridad previa. ¿Desea continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _backup.restoreFromFile(path);
      if (mounted) Restart.restartApp();
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _openBackupLog() async {
    final path = _backup.failureLogPath;
    if (path.isEmpty) return;
    final file = File(path);
    try {
      if (await file.exists()) {
        await Process.run('explorer.exe', ['/select,', file.path]);
      } else {
        await Process.run('explorer.exe', [file.parent.path]);
      }
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  int _correctionTab(IntegrityReport report) {
    final text = report.errors.join(' ').toLowerCase();
    if (text.contains('client_id')) return 1;
    if (text.contains('manicurista')) return 3;
    return 0;
  }

  Future<void> _runIntegrityCheck() async {
    try {
      final report = await _integrity.check();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.settingsDiagnostics),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.isHealthy
                        ? 'Sin errores de integridad.'
                        : 'Se encontraron problemas.',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('integrity_check: ${report.integrityStatus}'),
                  if (report.errors.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Errores',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    for (final error in report.errors) Text('• $error'),
                  ],
                  if (report.warnings.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Advertencias',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    for (final warning in report.warnings) Text('• $warning'),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            if (report.errors.isNotEmpty || report.warnings.isNotEmpty)
              FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _appData.requestTab(_correctionTab(report));
                },
                child: Text(l10n.settingsGoFix),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonClose),
            ),
          ],
        ),
      );
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _showPrivacyPolicy() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsPrivacy),
        content: const SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Text(
              'Diva Nails funciona completamente offline y no envía datos a '
              'servidores externos.\n\n'
              'La base de datos, los backups y los CSV se guardan localmente '
              'en las rutas configuradas. La base de datos no está cifrada; '
              'se recomienda proteger el equipo y limitar el acceso a esas '
              'carpetas.\n\n'
              'Los registros técnicos de fallos se guardan en la subcarpeta '
              'logs junto a la base de datos.\n\n'
              'Consulta PRIVACY.md para la política completa.',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  static const _colors = [
    ('Rosa', Color(0xFFE91E63)),
    ('Rojo', Color(0xFFF44336)),
    ('Naranja', Color(0xFFFF9800)),
    ('Ámbar', Color(0xFFFFC107)),
    ('Verde', Color(0xFF4CAF50)),
    ('Teal', Color(0xFF009688)),
    ('Azul', Color(0xFF2196F3)),
    ('Indigo', Color(0xFF3F51B5)),
    ('Morado', Color(0xFF9C27B0)),
    ('Gris', Color(0xFF607D8B)),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final svc = ThemeService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([svc, LocaleService.instance]),
      builder: (context, _) {
        final currentColor = svc.seedColor;
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).settingsTitle),
            centerTitle: true,
          ),
          body: KeyboardListener(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: _handleKeyEvent,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsDarkMode,
                          style: theme.textTheme.titleMedium,
                        ),
                        SwitchListTile(
                          title: Text(l10n.settingsEnableDarkMode),
                          value: svc.darkMode,
                          onChanged: (_) => svc.toggleDarkMode(),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsLanguage,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<Locale>(
                          segments: const [
                            ButtonSegment(
                              value: Locale('es'),
                              label: Text('Español'),
                            ),
                            ButtonSegment(
                              value: Locale('en'),
                              label: Text('English'),
                            ),
                          ],
                          selected: {LocaleService.instance.locale},
                          onSelectionChanged: (selection) =>
                              LocaleService.instance.setLocale(selection.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsColor,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: _colors.map((c) {
                            final (label, color) = c;
                            final selected =
                                color.toARGB32() == currentColor.toARGB32();
                            return GestureDetector(
                              onTap: () => svc.setColor(color),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                      border: selected
                                          ? Border.all(
                                              color:
                                                  theme.colorScheme.onSurface,
                                              width: 3,
                                            )
                                          : null,
                                    ),
                                    child: selected
                                        ? Icon(
                                            Icons.check,
                                            color:
                                                color.computeLuminance() > 0.5
                                                ? Colors.black
                                                : Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    label,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsRoutes,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              l10n.settingsDatabase,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'sqflite_common_ffi',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _dbDirCtrl,
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  border: const OutlineInputBorder(),
                                  hintText: _defaultDbDir,
                                  hintStyle: TextStyle(
                                    fontSize: 13,
                                    color: theme.hintColor,
                                  ),
                                ),
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(Icons.folder_open),
                              tooltip: 'Examinar',
                              onPressed: _browseDbDir,
                            ),
                            IconButton(
                              icon: const Icon(Icons.check),
                              tooltip: 'Aplicar',
                              onPressed: _applyDbDir,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              l10n.settingsExportExcel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Desktop / Downloads',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _exportCtrl,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    border: const OutlineInputBorder(),
                                    hintText: ExportSettingsService
                                        .instance
                                        .effectiveExportPath,
                                    hintStyle: TextStyle(
                                      fontSize: 13,
                                      color: theme.hintColor,
                                    ),
                                  ),
                                  style: const TextStyle(fontSize: 13),
                                  onChanged: (v) => ExportSettingsService
                                      .instance
                                      .setExportPath(v.trim()),
                                  onSubmitted: (v) async {
                                    final validation =
                                        await PathValidator.validateWritableDirectory(
                                          v,
                                        );
                                    if (validation != null) {
                                      ErrorHandler.showMessage(
                                        validation,
                                        isError: true,
                                      );
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.folder_open),
                                tooltip: 'Examinar',
                                onPressed: () async {
                                  final dir = await FilePicker.platform
                                      .getDirectoryPath();
                                  if (dir != null) {
                                    final validation =
                                        await PathValidator.validateWritableDirectory(
                                          dir,
                                        );
                                    if (validation != null) {
                                      ErrorHandler.showMessage(
                                        validation,
                                        isError: true,
                                      );
                                      return;
                                    }
                                    _exportCtrl.text = dir;
                                    ExportSettingsService.instance
                                        .setExportPath(dir);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsBackup,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Las copias se crean con una instantánea consistente '
                          'de SQLite y se verifican antes de restaurarlas.',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.hintColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_backup.lastFailureMessage != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'La última copia de seguridad falló.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _backup.lastFailureMessage!,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                                if (_backup.failureLogPath.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    _backup.failureLogPath,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onErrorContainer,
                                    ),
                                  ),
                                ],
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    icon: const Icon(
                                      Icons.description,
                                      size: 18,
                                    ),
                                    label: const Text('Ver registro'),
                                    onPressed: _openBackupLog,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.restore),
                            label: Text(l10n.settingsRestore),
                            onPressed: _restoreBackup,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsDiagnostics,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Revisa integrity_check, registros huérfanos y '
                                'valores históricos problemáticos.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.hintColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.health_and_safety),
                          label: Text(l10n.settingsVerify),
                          onPressed: _runIntegrityCheck,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.settingsColumns,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.restore),
                          label: Text(l10n.settingsResetWidths),
                          onPressed: _resetColumnWidths,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsPrivacy,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Funcionamiento offline, ubicación de datos y '
                                'recomendaciones de seguridad.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.hintColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.privacy_tip_outlined),
                          label: Text(l10n.settingsPrivacyAction),
                          onPressed: _showPrivacyPolicy,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsAbout,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _InfoRow(label: l10n.settingsName, value: 'Diva Nails'),
                        _InfoRow(
                          label: l10n.settingsVersion,
                          value: _appVersion.isNotEmpty
                              ? _appVersion
                              : 'Cargando...',
                        ),
                        _InfoRow(
                          label: l10n.settingsPurpose,
                          value: 'Gestión de servicios para spa de uñas',
                        ),
                        _InfoRow(
                          label: l10n.settingsBuiltWith,
                          value: 'Flutter + SQLite',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
