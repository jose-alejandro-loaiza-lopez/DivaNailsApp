import 'package:flutter/foundation.dart';

import '../../../application/services/business_finance_service.dart';
import '../../../domain/entities/business_finance_report.dart';
import '../../../domain/services/date_only.dart';
import '../../../services/time_config.dart';

enum IncomeDateMode { month, range }

class BusinessIncomeController extends ChangeNotifier {
  BusinessIncomeController(this._service, {DateTime Function()? clock})
    : _clock = clock ?? TimeConfig.today {
    final today = dateOnly(_clock());
    _month = DateTime(today.year, today.month);
    _applyMonth();
  }

  final BusinessFinanceService _service;
  final DateTime Function() _clock;

  late DateTime _month;
  late DateTime _from;
  late DateTime _to;
  IncomeDateMode _mode = IncomeDateMode.month;
  bool _loading = true;
  BusinessFinanceReport? _report;
  Object? _error;
  bool _disposed = false;
  int _requestId = 0;

  DateTime get month => _month;
  DateTime get from => _from;
  DateTime get to => _to;
  IncomeDateMode get mode => _mode;
  bool get loading => _loading;
  BusinessFinanceReport? get report => _report;
  Object? get error => _error;

  Future<void> initialize() => refresh();

  Future<void> refresh({bool refreshCatalogs = false}) async {
    final requestId = ++_requestId;
    _loading = true;
    _error = null;
    if (!_disposed) notifyListeners();
    try {
      final report = await _service.load(
        _from,
        _to,
        refreshCatalogs: refreshCatalogs,
      );
      if (_disposed || requestId != _requestId) return;
      _report = report;
    } catch (error) {
      if (_disposed || requestId != _requestId) return;
      _error = error;
    } finally {
      if (!_disposed && requestId == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void selectMode(IncomeDateMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    if (mode == IncomeDateMode.month) {
      _applyMonth();
    }
    refresh();
  }

  void selectMonth(DateTime value) {
    final year = value.year.clamp(2020, 2100);
    _month = DateTime(year, value.month);
    _mode = IncomeDateMode.month;
    _applyMonth();
    refresh();
  }

  void previousMonth() {
    _month = DateTime(_month.year, _month.month - 1);
    _applyMonth();
    refresh();
  }

  void nextMonth() {
    _month = DateTime(_month.year, _month.month + 1);
    _applyMonth();
    refresh();
  }

  void setFrom(DateTime value) {
    _from = dateOnly(value);
    if (_from.isAfter(_to)) {
      final previous = _from;
      _from = _to;
      _to = previous;
    }
    _mode = IncomeDateMode.range;
    refresh();
  }

  void setTo(DateTime value) {
    _to = dateOnly(value);
    if (_from.isAfter(_to)) {
      final previous = _to;
      _to = _from;
      _from = previous;
    }
    _mode = IncomeDateMode.range;
    refresh();
  }

  void _applyMonth() {
    _from = DateTime(_month.year, _month.month);
    _to = DateTime(_month.year, _month.month + 1, 0);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
