import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../application/app_container.dart';
import '../../application/services/client_service.dart';
import '../../domain/entities/client.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../domain/services/client_birthday.dart';
import '../../domain/services/validators.dart';
import '../../services/app_data.dart';
import '../../services/time_config.dart';
import '../../services/unsaved_changes_guard.dart';
import '../../utils/error_handler.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/smooth_scroll.dart';
import 'clients/birthday_dialog.dart';
import 'clients/client_appointments_dialog.dart';
import 'clients/client_display.dart';
import 'clients/client_row.dart';
import 'clients/client_row_controllers.dart';

double _tw(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: ui.TextDirection.ltr,
  );
  painter.layout();
  return painter.width;
}

class ClientsScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const ClientsScreen({super.key, this.container, this.appData});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  late final AppContainer _container;
  late final AppData _appData;
  late final ClientService _clientsService;
  late final DataChangeTracker _changes;
  final _guard = UnsavedChangesGuard.instance;
  final _dirtyOwner = Object();

  List<Client> _clients = [];
  Map<int, int> _appointmentCounts = {};
  bool _loading = true;
  String? _loadError;
  int _loadRequest = 0;
  final _rowControllers = <ClientRowControllers>[];
  final _newCtrl = ClientRowControllers();
  final _scrollCtrl = SmoothScrollController();
  String _search = '';
  double _phoneW = 120;
  double _birthW = 100;
  double _locW = 150;

  List<Client> get _filteredClients => filterClients(_clients, _search);

  void _recalcWidths(AppLocalizations l10n) {
    const pad = 28.0;
    const headerStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 14);
    const dataStyle = TextStyle(fontSize: 14);

    _phoneW = _tw(l10n.headerPhone, headerStyle) + pad;
    for (final controller in [_newCtrl, ..._rowControllers]) {
      final text = controller.phone.text.isEmpty
          ? '300 000 0000'
          : controller.phone.text;
      _phoneW = max(_phoneW, _tw(text, dataStyle) + pad);
    }

    _birthW = _tw(l10n.headerBirthday, headerStyle) + pad;
    for (final controller in [_newCtrl, ..._rowControllers]) {
      final text = birthdayLabel(controller.birthDay, controller.birthMonth);
      _birthW = max(
        _birthW,
        _tw(text.isEmpty ? 'DD/MM' : text, dataStyle) + pad,
      );
    }

    _locW = (_tw(l10n.headerLocation, headerStyle) + pad) * 2;
    for (final controller in [_newCtrl, ..._rowControllers]) {
      final text = controller.location.text.isEmpty
          ? l10n.headerLocation
          : controller.location.text;
      _locW = max(_locW, (_tw(text, dataStyle) + pad) * 2);
    }
  }

  @override
  void initState() {
    super.initState();
    _container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _clientsService = _container.clients;
    _changes = DataChangeTracker(source: _appData);
    _appData.addListener(_onAppDataChanged);
    _guard.register(_dirtyOwner, _hasUnsavedChanges);
    _load();
  }

  Future<void> _load() async {
    final request = ++_loadRequest;
    _loadError = null;
    try {
      final clients = await _clientsService.loadSorted();
      final counts = await _clientsService.appointmentCounts();
      if (!mounted || request != _loadRequest) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _clients = clients;
        _appointmentCounts = counts;
        _loading = false;
        _syncControllers();
        _recalcWidths(l10n);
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
    while (_rowControllers.length < _clients.length) {
      _rowControllers.add(ClientRowControllers());
    }
    while (_rowControllers.length > _clients.length) {
      _rowControllers.removeLast().dispose();
    }
    for (var i = 0; i < _clients.length; i++) {
      final controller = _rowControllers[i];
      final client = _clients[i];
      if (controller.phone.text != client.phone) {
        controller.phone.text = client.phone;
      }
      if (controller.name.text != client.name) {
        controller.name.text = client.name;
      }
      if (controller.lastName.text != client.lastName) {
        controller.lastName.text = client.lastName;
      }
      controller.birthDay = client.birthDay;
      controller.birthMonth = client.birthMonth;
      if (controller.location.text != client.location) {
        controller.location.text = client.location;
      }
    }
  }

  @override
  void dispose() {
    _appData.removeListener(_onAppDataChanged);
    _guard.unregister(_dirtyOwner);
    _newCtrl.dispose();
    _scrollCtrl.dispose();
    for (final controller in _rowControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onAppDataChanged() {
    final changed = _changes.poll();
    if (changed.contains(DataDomain.clients) ||
        changed.contains(DataDomain.appointments)) {
      _load();
    }
  }

  bool _hasUnsavedChanges() {
    if (_newCtrl.phone.text.isNotEmpty ||
        _newCtrl.name.text.isNotEmpty ||
        _newCtrl.lastName.text.isNotEmpty ||
        _newCtrl.location.text.isNotEmpty ||
        _newCtrl.birthDay != null ||
        _newCtrl.birthMonth != null) {
      return true;
    }
    for (var i = 0; i < _rowControllers.length && i < _clients.length; i++) {
      final controller = _rowControllers[i];
      final client = _clients[i];
      if (controller.phone.text != client.phone ||
          controller.name.text != client.name ||
          controller.lastName.text != client.lastName ||
          controller.birthDay != client.birthDay ||
          controller.birthMonth != client.birthMonth ||
          controller.location.text != client.location) {
        return true;
      }
    }
    return false;
  }

  Future<void> _saveNew() async {
    final l10n = AppLocalizations.of(context);
    try {
      await _clientsService.create(
        phone: _newCtrl.phone.text,
        name: _newCtrl.name.text,
        lastName: _newCtrl.lastName.text,
        birthDay: _newCtrl.birthDay,
        birthMonth: _newCtrl.birthMonth,
        location: _newCtrl.location.text,
      );
      _newCtrl.phone.clear();
      _newCtrl.name.clear();
      _newCtrl.lastName.clear();
      _newCtrl.birthDay = null;
      _newCtrl.birthMonth = null;
      _newCtrl.location.clear();
      _appData.notifyChanged([DataDomain.clients, DataDomain.appointments]);
      await _load();
      ErrorHandler.showMessage(l10n.savedClient);
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _saveRow(int index) async {
    if (index >= _rowControllers.length || index >= _clients.length) return;
    final controller = _rowControllers[index];
    try {
      final saved = await _clientsService.update(
        _clients[index],
        phone: controller.phone.text,
        name: controller.name.text,
        lastName: controller.lastName.text,
        birthDay: controller.birthDay,
        birthMonth: controller.birthMonth,
        location: controller.location.text,
      );
      controller.name.text = saved.name;
      controller.lastName.text = saved.lastName;
      controller.location.text = saved.location;
      _appData.notifyChanged([DataDomain.clients, DataDomain.appointments]);
      await _load();
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _delete(int index) async {
    if (index >= _clients.length) return;
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteClientTitle),
        content: Text(l10n.deleteClientQuestion(_clients[index].fullName)),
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
      await _clientsService.delete(_clients[index].id!);
      _appData.notifyChanged([DataDomain.clients, DataDomain.appointments]);
      await _load();
      ErrorHandler.showMessage('Eliminado correctamente');
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _showClientAppointments(Client client) async {
    try {
      final appointments = await _clientsService.appointmentsFor(client.id!);
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => ClientAppointmentsDialog(
          client: client,
          appointments: appointments,
          appData: _appData,
        ),
      );
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _editBirthday(
    void Function(int? day, int? month) onResult, {
    int? initialDay,
    int? initialMonth,
  }) async {
    final result = await showDialog<int?>(
      context: context,
      builder: (ctx) => BirthdayDialog(day: initialDay, month: initialMonth),
    );
    if (result == null) return;
    if (result == -1) {
      onResult(null, null);
    } else {
      onResult(result % 100, result ~/ 100);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).clientsTitle),
          centerTitle: true,
        ),
        body: ErrorRetryView(
          message: AppLocalizations.of(context).errorLoadClients,
          onRetry: _load,
        ),
      );
    }
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final filteredClients = _filteredClients;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).clientsTitle),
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
                  hintText: l10n.hintSearchClients,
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
                  _newTextField(
                    _newCtrl.phone,
                    _newCtrl.phoneFocus,
                    _phoneW,
                    theme,
                    TextInputType.phone,
                    hintText: l10n.headerPhone,
                  ),
                  _newFlexField(
                    _newCtrl.name,
                    _newCtrl.nameFocus,
                    2,
                    theme,
                    hintText: l10n.headerName,
                    capitalize: true,
                  ),
                  _newFlexField(
                    _newCtrl.lastName,
                    _newCtrl.lastNameFocus,
                    2,
                    theme,
                    hintText: l10n.headerLastName,
                    capitalize: true,
                  ),
                  _newBirthdayCell(_birthW, theme),
                  _newTextField(
                    _newCtrl.location,
                    _newCtrl.locationFocus,
                    _locW,
                    theme,
                    null,
                    hintText: l10n.headerLocation,
                    capitalize: true,
                  ),
                  SizedBox(
                    width: clientDeleteWidth + 8,
                    child: Center(
                      child: IconButton(
                        tooltip: l10n.tooltipSaveClient,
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
                _hFixed(l10n.headerPhone, _phoneW, theme),
                _hFlex(l10n.headerName, 2, theme),
                _hFlex(l10n.headerLastName, 2, theme),
                _hFixed(l10n.headerAppointments, 78, theme),
                _hFixed(l10n.headerBirthday, _birthW, theme),
                _hFixed(l10n.headerLocation, _locW, theme),
                const SizedBox(width: 6),
                const SizedBox(width: clientDeleteWidth - 6),
              ],
            ),
          ),
          Expanded(
            child: filteredClients.isEmpty
                ? Center(
                    child: Text(
                      _search.isEmpty ? l10n.emptyClients : l10n.emptySearch,
                      style: TextStyle(color: theme.hintColor),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollCtrl,
                    itemCount: filteredClients.length,
                    itemExtent: 48,
                    itemBuilder: (context, index) {
                      final clientIndex = _clients.indexOf(
                        filteredClients[index],
                      );
                      final client = _clients[clientIndex];
                      return ClientRow(
                        key: ValueKey('cli_${client.id}'),
                        controllers: _rowControllers[clientIndex],
                        even: clientIndex.isEven,
                        phoneW: _phoneW,
                        birthW: _birthW,
                        locW: _locW,
                        appointmentCount: _appointmentCounts[client.id] ?? 0,
                        isBirthdayToday: isBirthdayToday(
                          client,
                          TimeConfig.today(),
                        ),
                        onTapCitas: () => _showClientAppointments(client),
                        onEditBirthday: (setValues, day, month) async {
                          await _editBirthday(
                            (newDay, newMonth) => setValues(newDay, newMonth),
                            initialDay: day,
                            initialMonth: month,
                          );
                          _saveRow(clientIndex);
                        },
                        onDelete: () => _delete(clientIndex),
                        onSave: () => _saveRow(clientIndex),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _newTextField(
    TextEditingController controller,
    FocusNode focus,
    double width,
    ThemeData theme,
    TextInputType? keyboard, {
    String hintText = '',
    bool capitalize = false,
  }) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        focusNode: focus,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: InputBorder.none,
          hintText: hintText.isEmpty ? null : hintText,
          hintStyle: TextStyle(color: theme.hintColor, fontSize: 14),
        ),
        style: const TextStyle(fontSize: 14),
        keyboardType: keyboard,
        textCapitalization: capitalize
            ? TextCapitalization.words
            : TextCapitalization.none,
      ),
    );
  }

  Widget _newFlexField(
    TextEditingController controller,
    FocusNode focus,
    int flex,
    ThemeData theme, {
    String hintText = '',
    bool capitalize = false,
  }) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: controller,
        focusNode: focus,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: InputBorder.none,
          hintText: hintText.isEmpty ? null : hintText,
          hintStyle: TextStyle(color: theme.hintColor, fontSize: 14),
        ),
        style: const TextStyle(fontSize: 14),
        textCapitalization: capitalize
            ? TextCapitalization.words
            : TextCapitalization.none,
      ),
    );
  }

  Widget _newBirthdayCell(double width, ThemeData theme) {
    final text = birthdayLabel(_newCtrl.birthDay, _newCtrl.birthMonth);
    return SizedBox(
      width: width,
      child: GestureDetector(
        onTap: () => _editBirthday((day, month) {
          setState(() {
            _newCtrl.birthDay = day;
            _newCtrl.birthMonth = month;
          });
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Text(
            text.isEmpty ? 'DD/MM' : text,
            style: TextStyle(
              fontSize: 14,
              color: text.isEmpty ? theme.hintColor : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _hFixed(String text, double width, ThemeData theme) {
    return SizedBox(
      width: width,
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

  Widget _hFlex(String text, int flex, ThemeData theme) {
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
