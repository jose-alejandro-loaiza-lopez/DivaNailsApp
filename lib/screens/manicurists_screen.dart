import 'package:flutter/material.dart';

import '../../application/app_container.dart';
import '../../application/services/manicurist_service.dart';
import '../../domain/entities/manicurist.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../domain/services/validators.dart';
import '../../services/app_data.dart';
import '../../services/unsaved_changes_guard.dart';
import '../../utils/error_handler.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/smooth_scroll.dart';
import 'manicurists/manicurist_row.dart';

class ManicuristsScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const ManicuristsScreen({super.key, this.container, this.appData});

  @override
  State<ManicuristsScreen> createState() => _ManicuristsScreenState();
}

class _ManicuristsScreenState extends State<ManicuristsScreen> {
  late final AppContainer _container;
  late final AppData _appData;
  late final ManicuristService _service;
  late final DataChangeTracker _changes;
  final _guard = UnsavedChangesGuard.instance;
  final _dirtyOwner = Object();

  List<Manicurist> _manicurists = [];
  bool _loading = true;
  String? _loadError;
  int _loadRequest = 0;
  final _controllers = <ManicuristRowControllers>[];
  final _newCtrl = ManicuristRowControllers();
  final _newProfitCtrl = TextEditingController(text: '40');
  final _scrollCtrl = SmoothScrollController();
  String _search = '';

  List<Manicurist> get _filteredManicurists {
    if (_search.isEmpty) return _manicurists;
    final query = _search.toLowerCase();
    return _manicurists
        .where((manicurist) => manicurist.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _service = _container.manicurists;
    _changes = DataChangeTracker(source: _appData);
    _appData.addListener(_onAppDataChanged);
    _guard.register(_dirtyOwner, _hasUnsavedChanges);
    _load();
  }

  Future<void> _load() async {
    final request = ++_loadRequest;
    _loadError = null;
    try {
      final data = await _service.load();
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _manicurists = data;
        _loading = false;
        _syncControllers();
      });
    } catch (error) {
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _loading = false;
        _loadError = error.toString();
      });
    }
  }

  void _syncControllers() {
    final needed = _manicurists.length;
    while (_controllers.length < needed) {
      _controllers.add(ManicuristRowControllers());
    }
    while (_controllers.length > needed) {
      _controllers.removeLast().dispose();
    }
    for (var i = 0; i < _manicurists.length; i++) {
      final controller = _controllers[i];
      final manicurist = _manicurists[i];
      if (controller.name.text != manicurist.name) {
        controller.name.text = manicurist.name;
      }
      controller.profitText = manicurist.profitPercentage.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _appData.removeListener(_onAppDataChanged);
    _guard.unregister(_dirtyOwner);
    _newCtrl.dispose();
    _newProfitCtrl.dispose();
    for (final controller in _controllers) {
      controller.dispose();
    }
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onAppDataChanged() {
    final changed = _changes.poll();
    if (changed.contains(DataDomain.manicurists)) {
      _load();
    }
  }

  bool _hasUnsavedChanges() {
    if (_newCtrl.name.text.isNotEmpty || _newProfitCtrl.text.trim() != '40') {
      return true;
    }
    for (var i = 0; i < _controllers.length && i < _manicurists.length; i++) {
      final controller = _controllers[i];
      final manicurist = _manicurists[i];
      if (controller.name.text != manicurist.name ||
          controller.profitText !=
              manicurist.profitPercentage.toStringAsFixed(0)) {
        return true;
      }
    }
    return false;
  }

  Future<void> _saveNew() async {
    final l10n = AppLocalizations.of(context);
    try {
      await _service.save(
        name: _newCtrl.name.text,
        profitInput: _newProfitCtrl.text,
      );
      _newCtrl.name.clear();
      _newProfitCtrl.text = '40';
      _appData.notifyChanged([DataDomain.manicurists, DataDomain.appointments]);
      await _load();
      ErrorHandler.showMessage(l10n.savedManicurist);
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _saveRow(int index) async {
    if (index >= _controllers.length || index >= _manicurists.length) return;
    final controller = _controllers[index];
    try {
      await _service.save(
        current: _manicurists[index],
        name: controller.name.text,
        profitInput: controller.profitText,
      );
      _appData.notifyChanged([DataDomain.manicurists, DataDomain.appointments]);
      await _load();
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _delete(int index) async {
    if (index >= _manicurists.length) return;
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteManicuristTitle),
        content: Text(l10n.deleteManicuristQuestion(_manicurists[index].name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _service.delete(_manicurists[index].id!);
      _appData.notifyChanged([DataDomain.manicurists, DataDomain.appointments]);
      await _load();
      ErrorHandler.showMessage('Eliminado correctamente');
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).manicuristsTitle),
          centerTitle: true,
        ),
        body: ErrorRetryView(
          message: AppLocalizations.of(context).errorLoadManicurists,
          onRetry: _load,
        ),
      );
    }
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final filtered = _filteredManicurists;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).manicuristsTitle),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: SizedBox(
              height: 48,
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.hintSearchManicurists,
                  isDense: true,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (value) => setState(() => _search = value),
              ),
            ),
          ),
          if (_search.isEmpty)
            Container(
              height: 48,
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: TextField(
                      controller: _newCtrl.name,
                      focusNode: _newCtrl.nameFocus,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: InputBorder.none,
                        hintText: l10n.headerName,
                        hintStyle: TextStyle(
                          color: theme.hintColor,
                          fontSize: 14,
                        ),
                      ),
                      style: const TextStyle(fontSize: 14),
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      controller: _newProfitCtrl,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: InputBorder.none,
                        hintText: l10n.headerProfitPercent,
                        hintStyle: TextStyle(
                          color: theme.hintColor,
                          fontSize: 14,
                        ),
                        suffixText: '%',
                        suffixStyle: TextStyle(
                          fontSize: 12,
                          color: theme.hintColor,
                        ),
                      ),
                      style: const TextStyle(fontSize: 14),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Center(
                      child: IconButton(
                        tooltip: l10n.tooltipSaveManicurist,
                        icon: const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        onPressed: _saveNew,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_search.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Divider(height: 16, color: theme.dividerColor),
            ),
          if (_search.isNotEmpty) const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outline, width: 1),
              ),
            ),
            child: Row(
              children: [
                _hCell(l10n.headerName, 4, theme),
                _hCell(l10n.headerProfitPercent, 1, theme),
                const SizedBox(width: 6),
                const SizedBox(width: 42),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      _search.isEmpty
                          ? l10n.emptyManicurists
                          : l10n.emptySearch,
                      style: TextStyle(color: theme.hintColor),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollCtrl,
                    itemCount: filtered.length,
                    itemExtent: 48,
                    itemBuilder: (context, index) {
                      final manicuristIndex = _manicurists.indexOf(
                        filtered[index],
                      );
                      final manicurist = _manicurists[manicuristIndex];
                      return ManicuristRow(
                        key: ValueKey('man_${manicurist.id}'),
                        controllers: _controllers[manicuristIndex],
                        isNewRow: false,
                        even: manicuristIndex.isEven,
                        onDelete: () => _delete(manicuristIndex),
                        onSave: () => _saveRow(manicuristIndex),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _hCell(String text, int flex, ThemeData theme) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
