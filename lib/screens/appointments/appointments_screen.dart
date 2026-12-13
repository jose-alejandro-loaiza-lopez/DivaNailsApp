import 'package:flutter/material.dart';

import '../../application/app_container.dart';
import '../../application/services/schedule_service.dart';
import '../../domain/entities/appointment.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/manicurist.dart';
import '../../domain/entities/service.dart';
import '../../domain/services/appointment_sort.dart';
import '../../domain/services/number_parser.dart';
import '../../services/app_data.dart';
import '../../services/time_config.dart';
import '../../services/unsaved_changes_guard.dart';
import '../../utils/error_handler.dart';
import '../../utils/formatters.dart';
import '../../widgets/date_navigation_bar.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/smooth_scroll.dart';
import 'appointment_column_widths.dart';
import 'appointment_controllers.dart';
import 'appointment_header.dart';
import 'appointment_row.dart';
import 'client_selection_dialog.dart';
import 'manicurist_selection_dialog.dart';
import 'payment_dialog.dart';
import 'services_selection_dialog.dart';

class AppointmentsScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const AppointmentsScreen({super.key, this.container, this.appData});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final AppContainer _container;
  late final AppData _appData;
  late final ScheduleService _schedule;
  final _widths = AppointmentColumnWidths();
  late final DataChangeTracker _changes;
  final _guard = UnsavedChangesGuard.instance;
  final _dirtyOwner = Object();

  DateTime _selectedDate = TimeConfig.today();
  DateTime get _today => TimeConfig.today();

  List<Appointment> _appointments = [];
  List<Service> _services = [];
  List<Manicurist> _manicurists = [];
  List<Client> _clients = [];
  Map<int, int> _appointmentCounts = {};

  final _rowControllers = <AptRowControllers>[];
  final _hScrollCtrl = SmoothScrollController();
  final _hScrollBarCtrl = ScrollController();
  final _headerHCtrl = ScrollController();
  final _vScrollCtrl = SmoothScrollController();
  bool _isSyncingH = false;
  bool _loading = true;
  String? _loadError;
  int _loadRequest = 0;

  @override
  void initState() {
    super.initState();
    _container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _schedule = _container.schedule;
    _changes = DataChangeTracker(source: _appData);
    _appData.addListener(_onAppDataChanged);
    _guard.register(_dirtyOwner, _hasUnsavedChanges);
    _hScrollCtrl.addListener(_syncHeaderScroll);
    _hScrollCtrl.addListener(_syncToScrollBar);
    _hScrollBarCtrl.addListener(_syncFromScrollBar);
    _loadData();
  }

  void _syncHeaderScroll() {
    if (_headerHCtrl.hasClients && _hScrollCtrl.hasClients) {
      _headerHCtrl.jumpTo(_hScrollCtrl.offset);
    }
  }

  void _syncToScrollBar() {
    if (_isSyncingH || !_hScrollBarCtrl.hasClients) return;
    _isSyncingH = true;
    _hScrollBarCtrl.jumpTo(_hScrollCtrl.offset);
    _isSyncingH = false;
  }

  void _syncFromScrollBar() {
    if (_isSyncingH || !_hScrollCtrl.hasClients) return;
    _isSyncingH = true;
    _hScrollCtrl.jumpTo(_hScrollBarCtrl.offset);
    _isSyncingH = false;
  }

  @override
  void dispose() {
    _appData.removeListener(_onAppDataChanged);
    _guard.unregister(_dirtyOwner);
    _hScrollCtrl
      ..removeListener(_syncHeaderScroll)
      ..removeListener(_syncToScrollBar)
      ..dispose();
    _hScrollBarCtrl
      ..removeListener(_syncFromScrollBar)
      ..dispose();
    _headerHCtrl.dispose();
    _vScrollCtrl.dispose();
    for (final controller in _rowControllers) {
      controller.dispose();
    }
    _widths.dispose();
    super.dispose();
  }

  void _onAppDataChanged() {
    final targetDate = _appData.consumeNavigateToDate();
    final changed = _changes.poll();
    if (targetDate != null) {
      setState(() => _selectedDate = targetDate);
    }
    if (targetDate == null && changed.isEmpty) return;
    _loadData(
      refreshCatalogs: changed.any(
        (domain) =>
            domain == DataDomain.services ||
            domain == DataDomain.manicurists ||
            domain == DataDomain.clients,
      ),
    );
  }

  Future<void> _loadData({bool refreshCatalogs = false}) async {
    final request = ++_loadRequest;
    _loadError = null;
    try {
      final data = await _schedule.loadDay(
        _selectedDate,
        refreshCatalogs: refreshCatalogs,
      );
      if (!mounted || request != _loadRequest) return;
      setState(() {
        // The screen appends the newly saved appointment to this list, so it
        // must always be a growable copy, even for days with no records.
        _appointments = List<Appointment>.of(data.appointments);
        _services = data.services;
        _manicurists = data.manicurists;
        _clients = data.clients;
        _appointmentCounts = data.appointmentCounts;
        _loading = false;
        _syncControllers();
        _widths.recalculateMinimums();
      });
      await _widths.loadFromPreferences();
      await _widths.saveToPreferences();
    } catch (error) {
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _loading = false;
        _loadError = error.toString();
      });
    }
  }

  void _syncControllers() {
    final needed = _appointments.length + 1;
    while (_rowControllers.length < needed) {
      _rowControllers.add(AptRowControllers());
    }
    while (_rowControllers.length > needed) {
      _rowControllers.removeLast().dispose();
    }
    for (var i = 0; i < _appointments.length; i++) {
      final controller = _rowControllers[i];
      final appointment = _appointments[i];
      controller.clientId = appointment.clientId;
      final client = appointment.clientId != null
          ? _clients.cast<Client?>().firstWhere(
              (candidate) => candidate?.id == appointment.clientId,
              orElse: () => null,
            )
          : null;
      if (client != null) {
        controller.clientName = client.fullName;
        controller.clientPhone = client.phone;
      } else {
        controller.clientName = appointment.clientName;
        controller.clientPhone = appointment.clientPhone;
      }
      controller.time24 = appointment.time;
      controller.updateServices(appointment.serviceEntries, _services);
      controller.selectedManicuristId = appointment.manicuristId;
      if (appointment.manicuristId != null) {
        final manicurist = _manicurists.cast<Manicurist?>().firstWhere(
          (candidate) => candidate?.id == appointment.manicuristId,
          orElse: () => null,
        );
        controller.manicuristName =
            manicurist?.name ?? appointment.manicuristName;
      } else {
        controller.manicuristName = appointment.manicuristName;
      }
      controller.totalPrice = appointment.totalPrice;
      controller.updatePayments(appointment.payments);
      controller.adicional = appointment.adicional;
      controller.descripcion = appointment.descripcion;
      controller.descCtrl.text = appointment.descripcion;
      controller.adicCtrl.text = appointment.adicional != 0
          ? formatPrice(appointment.adicional)
          : '';
    }

    final last = _rowControllers.last;
    last.clientName = '';
    last.clientPhone = '';
    last.clientId = null;
    last.time24 = '';
    last.updateServices([], _services);
    last.selectedManicuristId = null;
    last.manicuristName = '';
    last.totalPrice = 0;
    last.updatePayments([]);
    last.descripcion = '';
    last.descCtrl.text = '';
    last.adicional = 0;
    last.adicCtrl.text = '';
  }

  bool get _isViewingPast =>
      !_appData.devMode && _selectedDate.isBefore(_today);

  bool _isPast(int index) {
    if (index >= _appointments.length) return false;
    return !_appData.devMode && _appointments[index].date.isBefore(_today);
  }

  void _moveToDate(DateTime date) {
    setState(() => _selectedDate = date);
    _loadData();
  }

  void _goPreviousDay() =>
      _moveToDate(_selectedDate.subtract(const Duration(days: 1)));

  void _goBack21Days() =>
      _moveToDate(_selectedDate.subtract(const Duration(days: 21)));

  void _goToToday() => _moveToDate(TimeConfig.today());

  void _goNextDay() => _moveToDate(_selectedDate.add(const Duration(days: 1)));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      locale: Localizations.localeOf(context),
      confirmText: AppLocalizations.of(context).commonAccept,
    );
    if (picked != null) _moveToDate(picked);
  }

  void _sortAppointments() {
    _appointments = sortAppointmentsByTime(_appointments);
  }

  bool _hasUnsavedChanges() {
    for (var index = 0; index < _rowControllers.length; index++) {
      final controller = _rowControllers[index];
      final total = controller.selectedServiceEntries.fold<double>(
        0,
        (sum, entry) => sum + entry.price,
      );
      final additional =
          parseDecimal(controller.adicCtrl.text) ?? controller.adicional;
      if (index >= _appointments.length) {
        if (controller.clientName.isNotEmpty ||
            controller.time24.isNotEmpty ||
            controller.selectedServiceEntries.isNotEmpty ||
            controller.selectedManicuristId != null ||
            controller.payments.isNotEmpty ||
            controller.descCtrl.text.isNotEmpty ||
            (controller.adicCtrl.text.trim().isNotEmpty && additional != 0)) {
          return true;
        }
        continue;
      }

      final current = _appointments[index];
      if (controller.clientName.trim() != current.clientName ||
          controller.clientId != current.clientId ||
          (controller.clientPhone ?? '') != current.clientPhone ||
          !_sameEntries(
            controller.selectedServiceEntries,
            current.serviceEntries,
          ) ||
          controller.selectedManicuristId != current.manicuristId ||
          controller.manicuristName != current.manicuristName ||
          total != current.totalPrice ||
          !_samePayments(controller.payments, current.payments) ||
          controller.time24 != current.time ||
          additional != current.adicional ||
          controller.descCtrl.text != current.descripcion) {
        return true;
      }
    }
    return false;
  }

  bool _sameEntries(List<ServiceEntry> a, List<ServiceEntry> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool _samePayments(List<PaymentEntry> a, List<PaymentEntry> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> _saveRow(int index) async {
    if (index >= _rowControllers.length) return;
    final controller = _rowControllers[index];

    final total = controller.selectedServiceEntries.fold<double>(
      0,
      (sum, entry) => sum + entry.price,
    );
    controller.totalPrice = total;

    final entries = List<ServiceEntry>.from(controller.selectedServiceEntries);
    final payments = List<PaymentEntry>.from(controller.payments);
    final hasContent =
        controller.clientName.isNotEmpty ||
        controller.time24.isNotEmpty ||
        entries.isNotEmpty ||
        controller.selectedManicuristId != null ||
        payments.isNotEmpty ||
        controller.descripcion.isNotEmpty ||
        controller.adicional != 0;
    if (!hasContent && index >= _appointments.length) return;

    final wasNew = index >= _appointments.length;
    final oldTime = wasNew ? null : _appointments[index].time;
    final draft = wasNew
        ? Appointment(
            clientName: controller.clientName.trim(),
            clientId: controller.clientId,
            clientPhone: controller.clientPhone ?? '',
            serviceEntries: entries,
            manicuristId: controller.selectedManicuristId,
            manicuristName: controller.manicuristName,
            date: _selectedDate,
            totalPrice: total,
            payments: payments,
            time: controller.time24,
            adicional: controller.adicional,
            descripcion: controller.descripcion,
          )
        : _appointments[index].copyWith(
            clientName: controller.clientName.trim(),
            clientId: controller.clientId,
            clearClientId: controller.clientId == null,
            clientPhone: controller.clientPhone ?? '',
            serviceEntries: entries,
            manicuristId: controller.selectedManicuristId,
            clearManicuristId: controller.selectedManicuristId == null,
            manicuristName: controller.manicuristName,
            totalPrice: total,
            payments: payments,
            time: controller.time24,
            adicional: controller.adicional,
            descripcion: controller.descripcion,
          );

    if (!wasNew && draft == _appointments[index]) return;

    try {
      final saved = await _schedule.save(draft);
      if (wasNew) {
        _appointments.add(saved);
      } else {
        _appointments[index] = saved;
      }

      final timeChanged = wasNew || oldTime != controller.time24;
      if (timeChanged) {
        _sortAppointments();
        _syncControllers();
      }
      if (mounted) setState(() {});
      _appData.notifyChanged([DataDomain.appointments, DataDomain.clients]);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _deleteAppointment(int index) async {
    if (index >= _appointments.length || _isPast(index)) return;
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAppointmentTitle),
        content: Text(
          l10n.deleteAppointmentQuestion(_appointments[index].clientName),
        ),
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
      await _schedule.delete(_appointments[index].id!);
      _appData.notifyChanged([DataDomain.appointments, DataDomain.clients]);
      await _loadData();
      ErrorHandler.showMessage('Eliminado correctamente');
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _selectServices(int index) async {
    if (index >= _rowControllers.length || _isPast(index)) return;
    final controller = _rowControllers[index];
    final result = await showDialog<List<int>>(
      context: context,
      builder: (ctx) => ServicesSelectionDialog(
        services: _services,
        selectedIds: controller.selectedServiceEntries
            .map((e) => e.serviceId)
            .toList(),
      ),
    );
    if (result == null) return;
    final entries = result.map((id) {
      final service = _services.cast<Service?>().firstWhere(
        (candidate) => candidate?.id == id,
        orElse: () => null,
      );
      return ServiceEntry(
        serviceId: id,
        name: service?.name ?? '',
        price: service?.price ?? 0,
      );
    }).toList();
    controller.updateServices(entries, _services);
    _saveRow(index);
  }

  Future<void> _selectManicurist(int index) async {
    if (index >= _rowControllers.length || _isPast(index)) return;
    final controller = _rowControllers[index];
    final result = await showDialog<int?>(
      context: context,
      builder: (ctx) => ManicuristSelectionDialog(
        manicurists: _manicurists,
        selectedId: controller.selectedManicuristId,
      ),
    );
    if (result == null || result == -1) return;
    controller.selectedManicuristId = result;
    controller.updateManicuristName(result, _manicurists);
    _saveRow(index);
  }

  Future<void> _configurePayment(int index) async {
    if (index >= _rowControllers.length) return;
    final controller = _rowControllers[index];
    final totalWithAdditional = controller.totalPrice + controller.adicional;
    final result = await showDialog<List<PaymentEntry>>(
      context: context,
      builder: (ctx) => PaymentDialog(
        total: totalWithAdditional,
        payments: List.from(controller.payments),
      ),
    );
    if (result == null) return;
    controller.updatePayments(result);
    _saveRow(index);
  }

  Future<void> _pickTime(int index) async {
    if (index >= _rowControllers.length || _isPast(index)) return;
    final controller = _rowControllers[index];
    var hour = TimeConfig.now().hour;
    var minute = 0;
    final parts = controller.time24.split(':');
    if (parts.length == 2) {
      final parsedHour = int.tryParse(parts[0]);
      final parsedMinute = int.tryParse(parts[1]);
      if (parsedHour != null && parsedMinute != null) {
        hour = parsedHour;
        minute = parsedMinute;
      }
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
      initialEntryMode: TimePickerEntryMode.dial,
      helpText: 'Select time',
      builder: (context, child) => Localizations.override(
        context: context,
        locale: const Locale('en', 'US'),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        ),
      ),
    );
    if (picked == null) return;
    controller.time24 =
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}';
    _saveRow(index);
  }

  Future<void> _pickClient(int index) async {
    if (index >= _rowControllers.length || _isPast(index)) return;
    final controller = _rowControllers[index];
    final result = await showDialog<Client>(
      context: context,
      builder: (ctx) => ClientSelectionDialog(
        clients: _clients,
        appointmentCounts: _appointmentCounts,
      ),
    );
    if (result == null) return;
    controller.clientName = result.fullName;
    controller.clientId = result.id;
    controller.clientPhone = result.phone;
    _saveRow(index);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).appointmentsTitle),
          centerTitle: true,
        ),
        body: ErrorRetryView(
          message: AppLocalizations.of(context).errorLoadAppointments,
          onRetry: () => _loadData(refreshCatalogs: true),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).appointmentsTitle),
        centerTitle: true,
      ),
      body: Column(
        children: [
          DateNavigationBar(
            selectedDate: _selectedDate,
            onPreviousDay: _goPreviousDay,
            onNextDay: _goNextDay,
            onJumpBack21Days: _goBack21Days,
            onGoToToday: _goToToday,
            onTapDate: _pickDate,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                _widths.viewportWidth = constraints.maxWidth;
                final total = _widths.totalWidth;
                final itemCount = _isViewingPast
                    ? _appointments.length
                    : _rowControllers.length;
                return Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      controller: _headerHCtrl,
                      physics: const NeverScrollableScrollPhysics(),
                      child: SizedBox(
                        width: total,
                        child: AppointmentHeaderRow(
                          horaW: _widths.hora,
                          clienteW: _widths.cliente,
                          telW: _widths.telefono,
                          serviciosW: _widths.servicios,
                          descW: _widths.descripcion,
                          manW: _widths.manicurista,
                          adicW: _widths.adicional,
                          pagoW: _widths.pago,
                          totalW: _widths.total,
                          onDividerDrag: (column, delta) => setState(
                            () => _widths.onDividerDrag(column, delta),
                          ),
                          onDividerDragEnd: _widths.saveToPreferences,
                        ),
                      ),
                    ),
                    Expanded(
                      child: RawScrollbar(
                        thumbVisibility: true,
                        thickness: 12,
                        controller: _vScrollCtrl,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          controller: _vScrollCtrl,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            controller: _hScrollCtrl,
                            child: SelectionArea(
                              child: SizedBox(
                                width: total,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (
                                      var index = 0;
                                      index < itemCount;
                                      index++
                                    )
                                      SizedBox(
                                        height: 48,
                                        child: _buildRow(index),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    RawScrollbar(
                      thumbVisibility: true,
                      thickness: 12,
                      controller: _hScrollBarCtrl,
                      child: SizedBox(
                        height: 12,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          controller: _hScrollBarCtrl,
                          child: SizedBox(width: total, height: 1),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(int index) {
    final isNew = !_isViewingPast && index == _appointments.length;
    final past = _isPast(index);
    final hasError = _rowControllers[index].hasPaymentError;
    return AppointmentRow(
      key: ValueKey('apt_$index'),
      controllers: _rowControllers[index],
      isNewRow: isNew,
      even: index.isEven,
      readOnly: past,
      hasPaymentError: hasError,
      horaW: _widths.hora,
      clienteW: _widths.cliente,
      telW: _widths.telefono,
      serviciosW: _widths.servicios,
      descW: _widths.descripcion,
      manW: _widths.manicurista,
      adicW: _widths.adicional,
      pagoW: _widths.pago,
      totalW: _widths.total,
      onTapClient: () => _pickClient(index),
      onTapServices: () => _selectServices(index),
      onTapManicurist: () => _selectManicurist(index),
      onTapPayment: () => _configurePayment(index),
      onTapTime: () => _pickTime(index),
      onDelete: (past || isNew) ? null : () => _deleteAppointment(index),
      onSave: () => _saveRow(index),
    );
  }
}
