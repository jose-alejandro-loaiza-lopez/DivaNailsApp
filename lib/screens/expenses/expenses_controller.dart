import 'package:flutter/foundation.dart';

import '../../../application/services/expense_service.dart';
import '../../../domain/services/date_only.dart';
import '../../../services/time_config.dart';

class ExpensesController extends ChangeNotifier {
  ExpensesController(this._service, {DateTime Function()? clock})
    : _clock = clock ?? TimeConfig.today {
    final today = dateOnly(_clock());
    _month = DateTime(today.year, today.month);
  }

  final ExpenseService _service;
  final DateTime Function() _clock;

  late DateTime _month;
  DateTime get month => _month;
  DateTime get from => _month;
  DateTime get to => DateTime(_month.year, _month.month + 1, 0);

  bool _loading = true;
  ExpenseDashboard? _dashboard;
  Object? _error;
  bool _disposed = false;
  int _requestId = 0;

  bool get loading => _loading;
  ExpenseDashboard? get dashboard => _dashboard;
  Object? get error => _error;

  Future<void> initialize() => refresh();

  Future<void> refresh() async {
    final requestId = ++_requestId;
    _loading = true;
    _error = null;
    if (!_disposed) notifyListeners();
    try {
      final dashboard = await _service.loadDashboard(from, to);
      if (_disposed || requestId != _requestId) return;
      _dashboard = dashboard;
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

  void previousMonth() {
    _month = DateTime(_month.year, _month.month - 1);
    refresh();
  }

  void nextMonth() {
    _month = DateTime(_month.year, _month.month + 1);
    refresh();
  }

  void currentMonth() {
    final today = dateOnly(_clock());
    _month = DateTime(today.year, today.month);
    refresh();
  }

  void selectMonth(DateTime value) {
    _month = DateTime(value.year, value.month);
    refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
