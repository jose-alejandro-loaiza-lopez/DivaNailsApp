import 'package:flutter/foundation.dart';

/// Data domains that can invalidate different parts of the UI.
enum DataDomain {
  appointments,
  clients,
  services,
  manicurists,
  expenses,
  businessProfile,
}

class AppData extends ChangeNotifier {
  static final AppData instance = AppData._();
  AppData._();

  bool devMode = false;
  DateTime? _navigateToDate;
  int? _requestedTab;
  final Map<DataDomain, int> _revisions = {
    for (final domain in DataDomain.values) domain: 0,
  };

  void toggleDevMode() {
    devMode = !devMode;
    notifyListeners();
  }

  int revisionOf(DataDomain domain) => _revisions[domain]!;

  /// Notifies subscribed screens. Passing no domains keeps the legacy
  /// behaviour and marks every domain as changed.
  void notifyChanged([Iterable<DataDomain> domains = const []]) {
    final targets = domains.isEmpty ? DataDomain.values : domains;
    for (final domain in targets) {
      _revisions[domain] = _revisions[domain]! + 1;
    }
    notifyListeners();
  }

  DateTime? get navigateToDate => _navigateToDate;

  void requestNavigateToDate(DateTime date) {
    _navigateToDate = date;
    notifyListeners();
  }

  DateTime? consumeNavigateToDate() {
    final date = _navigateToDate;
    _navigateToDate = null;
    return date;
  }

  void requestTab(int index) {
    _requestedTab = index;
    notifyListeners();
  }

  int? consumeRequestedTab() {
    final index = _requestedTab;
    _requestedTab = null;
    return index;
  }
}

/// Tracks revision changes per screen and returns only the domains that
/// changed since the previous poll.
class DataChangeTracker {
  DataChangeTracker({AppData? source})
    : _source = source ?? AppData.instance,
      _seen = {
        for (final domain in DataDomain.values)
          domain: (source ?? AppData.instance).revisionOf(domain),
      };

  final AppData _source;
  final Map<DataDomain, int> _seen;

  Set<DataDomain> poll() {
    final changed = <DataDomain>{};
    for (final domain in DataDomain.values) {
      final revision = _source.revisionOf(domain);
      if (revision != _seen[domain]) {
        _seen[domain] = revision;
        changed.add(domain);
      }
    }
    return changed;
  }
}
