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
import '../services/navigation_settings_service.dart';
import '../services/path_validator.dart';
import '../services/pin_settings_service.dart';
import '../services/theme_service.dart';
import '../services/translation_service.dart';
import '../services/app_data.dart';
import 'appointments/appointment_column_widths.dart';
import '../utils/app_logger.dart';
import '../utils/error_handler.dart';
import '../widgets/pin_dialogs.dart';
import '../widgets/smooth_scroll.dart';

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
  final _scrollCtrl = SmoothScrollController();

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
    _scrollCtrl.dispose();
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
    final l10n = AppLocalizations.of(context);
    if (_appData.devMode) {
      ErrorHandler.showMessage(l10n.devModeOn);
    } else {
      ErrorHandler.showMessage(l10n.devModeOff, isError: true);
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
    final l10n = AppLocalizations.of(context);
    final isReset = newDir.isEmpty;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.changeDbTitle),
        content: Text(
          isReset ? l10n.changeDbResetContent : l10n.changeDbContent,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonAccept),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _location.prepareMigration(newDir);
    if (mounted) Restart.restartApp();
  }

  Future<void> _resetColumnWidths() async {
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.resetWidthsTitle),
        content: Text(l10n.resetWidthsContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonAccept),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AppointmentColumnWidths.clearSavedPreferences();
    if (mounted) Restart.restartApp();
  }

  Future<void> _restoreBackup() async {
    final l10n = AppLocalizations.of(context);
    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: l10n.restoreBackupTitle,
      type: FileType.custom,
      allowedExtensions: ['db'],
    );
    final path = picked?.files.single.path;
    if (path == null) return;
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.restoreBackupTitle),
        content: Text(l10n.restoreBackupContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonRestore),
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

  Future<void> _openErrorLog() => AppLogger.instance.openLog();

  Future<void> _onPinProtectionChanged(bool value) async {
    final l10n = AppLocalizations.of(context);
    final pin = PinSettingsService.instance;
    if (value) {
      final saved = await showSetPinDialog(
        context,
        service: pin,
        title: l10n.pinSetTitle,
        message: l10n.pinSetMessage,
      );
      if (saved == true && mounted) {
        ErrorHandler.showMessage(l10n.pinEnabledMessage);
      }
      return;
    }
    final verified = await showPinVerificationDialog(
      context,
      service: pin,
      title: l10n.pinDisableTitle,
      message: l10n.pinDisableMessage,
    );
    if (verified != true) return;
    await pin.clearPin();
    if (mounted) ErrorHandler.showMessage(l10n.pinDisabledMessage);
  }

  Future<void> _changePin() async {
    final l10n = AppLocalizations.of(context);
    final saved = await showSetPinDialog(
      context,
      service: PinSettingsService.instance,
      title: l10n.pinChangeTitle,
      message: l10n.pinChangeMessage,
      requireCurrent: true,
    );
    if (saved == true && mounted) {
      ErrorHandler.showMessage(l10n.pinChangedMessage);
    }
  }

  int _correctionTab(IntegrityReport report) {
    final text = [...report.errors, ...report.warnings].join(' ').toLowerCase();
    if (text.contains('client_id')) return 1;
    if (text.contains('manicurista')) return 3;
    if (text.contains('gastos fijos') || text.contains('pagos fijos')) return 5;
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
            child: SmoothSingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.isHealthy
                        ? l10n.integrityHealthy
                        : l10n.integrityProblems,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'integrity_check: '
                    '${TranslationService.instance.translate(report.integrityStatus)}',
                  ),
                  if (report.errors.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.diagnosticsErrors,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    for (final error in report.errors)
                      Text('• ${TranslationService.instance.translate(error)}'),
                  ],
                  if (report.warnings.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.diagnosticsWarnings,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    for (final warning in report.warnings)
                      Text(
                        '• ${TranslationService.instance.translate(warning)}',
                      ),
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
        content: SizedBox(
          width: 520,
          child: SmoothSingleChildScrollView(
            child: Text(l10n.privacyPolicyText),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  String _colorLabel(BuildContext context, String label) {
    if (Localizations.localeOf(context).languageCode != 'en') return label;
    const english = {
      'Rosa': 'Pink',
      'Rojo': 'Red',
      'Naranja': 'Orange',
      'Ámbar': 'Amber',
      'Verde': 'Green',
      'Teal': 'Teal',
      'Azul': 'Blue',
      'Indigo': 'Indigo',
      'Morado': 'Purple',
      'Gris': 'Gray',
    };
    return english[label] ?? label;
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
    final l10n = AppLocalizations.of(context);
    final svc = ThemeService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([
        svc,
        LocaleService.instance,
        NavigationSettingsService.instance,
        PinSettingsService.instance,
      ]),
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settingsTitle), centerTitle: true),
          body: KeyboardListener(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: _handleKeyEvent,
            child: SingleChildScrollView(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final appearance = _appearanceSection(context, svc);
                      final security = _securitySection(context);
                      final data = _dataSection(context);
                      final maintenance = _maintenanceSection(context);
                      final information = _informationSection(context);
                      const gap = SizedBox(height: 14);
                      if (constraints.maxWidth < 1000) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            appearance,
                            gap,
                            security,
                            gap,
                            data,
                            gap,
                            maintenance,
                            gap,
                            information,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [appearance, gap, security, gap, data],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [maintenance, gap, information],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _appearanceSection(BuildContext context, ThemeService svc) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final nav = NavigationSettingsService.instance;
    final currentColor = svc.seedColor;
    return _SettingsSection(
      icon: Icons.palette_outlined,
      title: l10n.settingsAppearance,
      description: l10n.settingsAppearanceDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.settingsDarkMode),
            value: svc.darkMode,
            onChanged: (_) => svc.toggleDarkMode(),
          ),
          const Divider(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final language = _SettingGroup(
                label: l10n.settingsLanguage,
                child: SegmentedButton<Locale>(
                  segments: const [
                    ButtonSegment(value: Locale('es'), label: Text('Español')),
                    ButtonSegment(value: Locale('en'), label: Text('English')),
                  ],
                  selected: {LocaleService.instance.locale},
                  onSelectionChanged: (selection) =>
                      LocaleService.instance.setLocale(selection.first),
                ),
              );
              final navigation = _SettingGroup(
                label: l10n.settingsNavPosition,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegmentedButton<NavigationPosition>(
                      segments: [
                        ButtonSegment(
                          value: NavigationPosition.bottom,
                          icon: const Icon(
                            Icons.vertical_align_bottom,
                            size: 18,
                          ),
                          label: Text(l10n.settingsNavBottom),
                        ),
                        ButtonSegment(
                          value: NavigationPosition.side,
                          icon: const Icon(
                            Icons.view_sidebar_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.settingsNavSide),
                        ),
                      ],
                      selected: {nav.position},
                      onSelectionChanged: (selection) =>
                          nav.setPosition(selection.first),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.settingsNavHelp,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
              if (constraints.maxWidth < 540) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [language, const SizedBox(height: 14), navigation],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: language),
                  const SizedBox(width: 16),
                  Expanded(child: navigation),
                ],
              );
            },
          ),
          const Divider(height: 24),
          _SettingGroup(
            label: l10n.settingsColor,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _colors.map((c) {
                final (label, color) = c;
                final selected = color.toARGB32() == currentColor.toARGB32();
                return GestureDetector(
                  onTap: () => svc.setColor(color),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: theme.colorScheme.onSurface,
                                  width: 3,
                                )
                              : null,
                        ),
                        child: selected
                            ? Icon(
                                Icons.check,
                                color: color.computeLuminance() > 0.5
                                    ? Colors.black
                                    : Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _colorLabel(context, label),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _securitySection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final pin = PinSettingsService.instance;
    return _SettingsSection(
      icon: Icons.lock_outline,
      title: l10n.settingsSecurity,
      description: l10n.settingsSecurityDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: pin.enabled,
            onChanged: _onPinProtectionChanged,
            title: Text(l10n.settingsPinProtection),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                l10n.settingsPinProtectionDescription,
                style: TextStyle(
                  fontSize: 11,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (pin.enabled) ...[
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.password, size: 18),
                label: Text(l10n.settingsPinChange),
                onPressed: _changePin,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dataSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return _SettingsSection(
      icon: Icons.storage_outlined,
      title: l10n.settingsData,
      description: l10n.settingsDataDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SettingGroup(
            label: l10n.settingsDatabase,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _dbDirCtrl,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      border: const OutlineInputBorder(),
                      hintText: _defaultDbDir,
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: theme.hintColor,
                      ),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.folder_open, size: 20),
                  tooltip: l10n.commonBrowse,
                  onPressed: _browseDbDir,
                ),
                IconButton(
                  icon: const Icon(Icons.check, size: 20),
                  tooltip: l10n.commonApply,
                  onPressed: _applyDbDir,
                ),
              ],
            ),
          ),
          const Divider(height: 24),
          _SettingGroup(
            label: l10n.settingsExportExcel,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _exportCtrl,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      border: const OutlineInputBorder(),
                      hintText:
                          ExportSettingsService.instance.effectiveExportPath,
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: theme.hintColor,
                      ),
                    ),
                    style: const TextStyle(fontSize: 13),
                    onChanged: (value) => ExportSettingsService.instance
                        .setExportPath(value.trim()),
                    onSubmitted: (value) async {
                      final validation =
                          await PathValidator.validateWritableDirectory(value);
                      if (validation != null) {
                        ErrorHandler.showMessage(validation, isError: true);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.folder_open, size: 20),
                  tooltip: l10n.commonBrowse,
                  onPressed: () async {
                    final dir = await FilePicker.platform.getDirectoryPath();
                    if (dir != null) {
                      final validation =
                          await PathValidator.validateWritableDirectory(dir);
                      if (validation != null) {
                        ErrorHandler.showMessage(validation, isError: true);
                        return;
                      }
                      _exportCtrl.text = dir;
                      ExportSettingsService.instance.setExportPath(dir);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _maintenanceSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return _SettingsSection(
      icon: Icons.build_outlined,
      title: l10n.settingsMaintenance,
      description: l10n.settingsMaintenanceDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SettingGroup(
            label: l10n.settingsBackup,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.backupDescription,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (_backup.lastFailureMessage != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.backupFailed,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _backup.lastFailureMessage!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        if (_backup.failureLogPath.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            _backup.failureLogPath,
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ],
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.description, size: 16),
                            label: Text(l10n.viewLog),
                            onPressed: _openBackupLog,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.restore, size: 18),
                    label: Text(l10n.settingsRestore),
                    onPressed: _restoreBackup,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 24),
          _ActionRow(
            icon: Icons.health_and_safety_outlined,
            title: l10n.settingsDiagnostics,
            description: l10n.diagnosticsDescription,
            action: OutlinedButton.icon(
              icon: const Icon(Icons.play_arrow, size: 18),
              label: Text(l10n.settingsVerify),
              onPressed: _runIntegrityCheck,
            ),
          ),
          const Divider(height: 24),
          _ActionRow(
            icon: Icons.bug_report_outlined,
            title: l10n.settingsErrorLog,
            description: l10n.settingsErrorLogDescription,
            action: OutlinedButton.icon(
              icon: const Icon(Icons.description_outlined, size: 18),
              label: Text(l10n.settingsOpenLogs),
              onPressed: _openErrorLog,
            ),
          ),
          const Divider(height: 24),
          _ActionRow(
            icon: Icons.view_column_outlined,
            title: l10n.settingsColumns,
            action: OutlinedButton.icon(
              icon: const Icon(Icons.restore, size: 18),
              label: Text(l10n.settingsResetWidths),
              onPressed: _resetColumnWidths,
            ),
          ),
        ],
      ),
    );
  }

  Widget _informationSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsSection(
      icon: Icons.info_outline,
      title: l10n.settingsInformation,
      description: l10n.settingsInformationDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ActionRow(
            icon: Icons.privacy_tip_outlined,
            title: l10n.settingsPrivacy,
            description: l10n.privacyDescription,
            action: OutlinedButton.icon(
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.settingsPrivacyAction),
              onPressed: _showPrivacyPolicy,
            ),
          ),
          const Divider(height: 24),
          _SettingGroup(
            label: l10n.settingsAbout,
            child: Column(
              children: [
                _InfoRow(label: l10n.settingsName, value: 'Diva Nails'),
                _InfoRow(
                  label: l10n.settingsVersion,
                  value: _appVersion.isNotEmpty
                      ? _appVersion
                      : l10n.commonLoading,
                ),
                _InfoRow(label: l10n.settingsPurpose, value: l10n.purposeValue),
                _InfoRow(
                  label: l10n.settingsBuiltWith,
                  value: 'Flutter + SQLite',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.child,
    this.description,
  });

  final IconData icon;
  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          description!,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _SettingGroup extends StatelessWidget {
  const _SettingGroup({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.action,
    this.description,
  });

  final IconData icon;
  final String title;
  final String? description;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: 2),
                Text(
                  description!,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 8),
        Align(alignment: Alignment.centerRight, child: action),
      ],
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
