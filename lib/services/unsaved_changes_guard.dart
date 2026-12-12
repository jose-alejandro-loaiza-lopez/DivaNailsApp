/// Registry of screens with pending edits that have not been persisted.
class UnsavedChangesGuard {
  UnsavedChangesGuard._();

  static final UnsavedChangesGuard instance = UnsavedChangesGuard._();

  final Map<Object, bool Function()> _checks = {};

  void register(Object owner, bool Function() hasChanges) {
    _checks[owner] = hasChanges;
  }

  void unregister(Object owner) {
    _checks.remove(owner);
  }

  bool get hasUnsavedChanges => _checks.values.any((check) => check());

  void clear() => _checks.clear();
}
