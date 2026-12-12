import 'package:diva_nails/services/unsaved_changes_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final guard = UnsavedChangesGuard.instance;

  tearDown(guard.clear);

  test('tracks registered editors with pending changes', () {
    final owner = Object();
    var dirty = false;
    guard.register(owner, () => dirty);

    expect(guard.hasUnsavedChanges, isFalse);
    dirty = true;
    expect(guard.hasUnsavedChanges, isTrue);

    guard.unregister(owner);
    expect(guard.hasUnsavedChanges, isFalse);
  });
}
