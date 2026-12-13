import 'package:flutter/foundation.dart';

import '../../application/services/stats_service.dart';
import '../../domain/services/date_only.dart';
import '../../domain/services/iso_week.dart';
import '../../domain/services/stats_calculator.dart';
import '../../services/time_config.dart';

enum StatsDateMode { range, week }

/// Presentation state for the cash report screen.
///
/// The controller owns week navigation and data loading; the widgets only
/// render the resulting [PeriodStats].
class StatsController extends ChangeNotifier {
  StatsController(this._service, {DateTime Function()? clock})
    : _today = clock ?? TimeConfig.today {
    final today = _today();
    _from = today;
    _to = today;
    _initWeek();
  }

  final StatsService _service;
  final DateTime Function() _today;

  late DateTime _from;
  late DateTime _to;
  StatsDateMode _mode = StatsDateMode.week;
  late int _weekNumber;
  late int _weekYear;
  bool _loading = true;
  StatsSnapshot? _snapshot;
  PeriodStats _stats = calculatePeriodStats(
    appointments: const [],
    manicurists: const [],
  );
  Object? _error;
  bool _disposed = false;
  int _requestId = 0;

  DateTime get from => _from;
  DateTime get to => _to;
  StatsDateMode get mode => _mode;
  int get weekNumber => _weekNumber;
  int get weekYear => _weekYear;
  bool get loading => _loading;
  StatsSnapshot? get snapshot => _snapshot;
  Object? get error => _error;

  PeriodStats get stats => _stats;

  Future<void> initialize() => refresh();

  Future<void> refresh({bool refreshCatalogs = false}) async {
    final requestId = ++_requestId;
    _loading = true;
    _error = null;
    _notify();
    try {
      final snapshot = await _service.load(
        _from,
        _to,
        refreshCatalogs: refreshCatalogs,
      );
      if (_disposed || requestId != _requestId) return;
      _snapshot = snapshot;
      _stats = snapshot.stats;
    } catch (error) {
      if (_disposed || requestId != _requestId) return;
      _error = error;
    } finally {
      if (!_disposed && requestId == _requestId) {
        _loading = false;
        _notify();
      }
    }
  }

  void selectMode(StatsDateMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    if (mode == StatsDateMode.range) {
      final today = _today();
      _from = today;
      _to = today;
    } else {
      _initWeek();
    }
    refresh();
  }

  void previousWeek() {
    _weekNumber--;
    if (_weekNumber < 1) {
      _weekYear--;
      _weekNumber = isoWeeksInYear(_weekYear);
    }
    _applyWeek();
    refresh();
  }

  void nextWeek() {
    final maxWeeks = isoWeeksInYear(_weekYear);
    _weekNumber++;
    if (_weekNumber > maxWeeks) {
      _weekNumber = 1;
      _weekYear++;
    }
    _applyWeek();
    refresh();
  }

  void goToToday() {
    if (_mode == StatsDateMode.week) {
      _initWeek();
    } else {
      final today = _today();
      _from = today;
      _to = today;
    }
    refresh();
  }

  void selectWeek(int week, int year) {
    _weekNumber = week;
    _weekYear = year;
    _applyWeek();
    refresh();
  }

  void setFrom(DateTime date) {
    _from = dateOnly(date);
    if (_from.isAfter(_to)) {
      final previousFrom = _from;
      _from = _to;
      _to = previousFrom;
    }
    refresh();
  }

  void setTo(DateTime date) {
    _to = dateOnly(date);
    if (_from.isAfter(_to)) {
      final previousTo = _to;
      _to = _from;
      _from = previousTo;
    }
    refresh();
  }

  void _initWeek() {
    final week = isoWeekOf(_today());
    _weekNumber = week.week;
    _weekYear = week.year;
    _applyWeek();
  }

  void _applyWeek() {
    final monday = mondayOfIsoWeek(_weekYear, _weekNumber);
    _from = dateOnly(monday);
    _to = dateOnly(monday.add(const Duration(days: 6)));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
