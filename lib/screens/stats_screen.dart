import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_container.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/app_data.dart';
import '../../services/export_settings_service.dart';
import '../../utils/error_handler.dart';
import '../../widgets/error_retry_view.dart';
import 'stats/stats_controller.dart';
import 'stats/stats_summary.dart';
import 'stats/week_picker_dialog.dart';

class StatsScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const StatsScreen({super.key, this.container, this.appData});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late final AppContainer _container;
  late final AppData _appData;
  late final StatsController _controller;
  late final DataChangeTracker _changes;

  @override
  void initState() {
    super.initState();
    _container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _controller = StatsController(_container.stats);
    _changes = DataChangeTracker(source: _appData);
    _appData.addListener(_onAppDataChanged);
    _controller.initialize();
  }

  void _onAppDataChanged() {
    final changed = _changes.poll();
    if (changed.isEmpty) return;
    _controller.refresh(
      refreshCatalogs: changed.any(
        (domain) =>
            domain == DataDomain.services ||
            domain == DataDomain.manicurists ||
            domain == DataDomain.clients,
      ),
    );
  }

  @override
  void dispose() {
    _appData.removeListener(_onAppDataChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _controller.from,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      locale: Localizations.localeOf(context),
      confirmText: AppLocalizations.of(context).commonAccept,
    );
    if (picked != null) _controller.setFrom(picked);
  }

  Future<void> _pickTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _controller.to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      locale: Localizations.localeOf(context),
      confirmText: AppLocalizations.of(context).commonAccept,
    );
    if (picked != null) _controller.setTo(picked);
  }

  Future<void> _pickWeek() async {
    final selected = await showWeekPickerDialog(
      context: context,
      year: _controller.weekYear,
      week: _controller.weekNumber,
    );
    if (selected != null) {
      _controller.selectWeek(selected.week, selected.year);
    }
  }

  Future<void> _export() async {
    final snapshot = _controller.snapshot;
    if (snapshot == null || snapshot.appointments.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final header = [
      l10n.headerDate,
      l10n.headerTime,
      l10n.headerClient,
      l10n.headerPhone,
      l10n.headerServices,
      l10n.headerManicurist,
      l10n.headerDescription,
      l10n.headerAdditional,
      l10n.headerPayment,
      l10n.headerTotal,
    ].join(';');
    try {
      final file = await _container.reports.exportCsv(
        directory: ExportSettingsService.instance.effectiveExportPath,
        from: _controller.from,
        to: _controller.to,
        appointments: snapshot.appointments,
        services: snapshot.services,
        manicurists: snapshot.manicurists,
        clients: snapshot.clients,
        header: header,
      );
      ErrorHandler.showMessage(l10n.exportedTo(file.path));
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final l10n = AppLocalizations.of(context);
        final hasData = _controller.snapshot?.appointments.isNotEmpty ?? false;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.cashTitle),
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: l10n.summaryExportExcel,
                icon: const Icon(Icons.file_download_outlined),
                onPressed: hasData ? _export : null,
              ),
            ],
          ),
          body: Column(
            children: [
              _DateControls(
                controller: _controller,
                onPickWeek: _pickWeek,
                onPickFrom: _pickFrom,
                onPickTo: _pickTo,
              ),
              Expanded(child: _buildContent(theme)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(ThemeData theme) {
    if (_controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_controller.error != null) {
      return ErrorRetryView(
        message: AppLocalizations.of(context).errorLoadRecords,
        onRetry: _controller.refresh,
      );
    }
    final snapshot = _controller.snapshot;
    if (snapshot == null || snapshot.appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              AppLocalizations.of(context).emptyCash,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    return StatsSummary(stats: _controller.stats, onExport: _export);
  }
}

class _DateControls extends StatelessWidget {
  const _DateControls({
    required this.controller,
    required this.onPickWeek,
    required this.onPickFrom,
    required this.onPickTo,
  });

  final StatsController controller;
  final VoidCallback onPickWeek;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final segmented = SegmentedButton<StatsDateMode>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: StatsDateMode.week,
          icon: const Icon(Icons.calendar_view_week_outlined, size: 18),
          label: Text(l10n.summaryWeek),
        ),
        ButtonSegment(
          value: StatsDateMode.range,
          icon: const Icon(Icons.date_range_outlined, size: 18),
          label: Text(l10n.summaryRange),
        ),
      ],
      selected: {controller.mode},
      onSelectionChanged: (selection) => controller.selectMode(selection.first),
    );
    final period = controller.mode == StatsDateMode.week
        ? _weekNavigator(context)
        : _rangePicker(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 820) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: segmented,
                        ),
                        const SizedBox(height: 10),
                        period,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      segmented,
                      const SizedBox(width: 12),
                      Expanded(child: period),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _weekNavigator(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.cashPreviousWeek,
            icon: const Icon(Icons.chevron_left),
            onPressed: controller.previousWeek,
          ),
          Expanded(
            child: InkWell(
              onTap: onPickWeek,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    Text(
                      '${l10n.summaryWeek} ${controller.weekNumber}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${DateFormat('d/M', locale).format(controller.from)} – '
                      '${DateFormat('d/M/yyyy', locale).format(controller.to)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.cashNextWeek,
            icon: const Icon(Icons.chevron_right),
            onPressed: controller.nextWeek,
          ),
          IconButton(
            tooltip: l10n.cashCurrentPeriod,
            icon: const Icon(Icons.today_outlined),
            onPressed: controller.goToToday,
          ),
        ],
      ),
    );
  }

  Widget _rangePicker(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _DateButton(
            label: l10n.dateFrom,
            date: controller.from,
            onTap: onPickFrom,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward, size: 18),
        ),
        Expanded(
          child: _DateButton(
            label: l10n.dateTo,
            date: controller.to,
            onTap: onPickTo,
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: l10n.cashCurrentPeriod,
          icon: const Icon(Icons.today_outlined),
          onPressed: controller.goToToday,
        ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    DateFormat(
                      'd/M/yyyy',
                      Localizations.localeOf(context).languageCode,
                    ).format(date),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
