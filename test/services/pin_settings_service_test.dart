import 'package:diva_nails/services/pin_settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final service = PinSettingsService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await service.load();
  });

  test('starts disabled without a PIN', () {
    expect(service.loaded, isTrue);
    expect(service.enabled, isFalse);
    expect(service.hasPin, isFalse);
    expect(service.protectsTab(4), isFalse);
    expect(service.protectsTab(5), isFalse);
    expect(service.protectsTab(6), isFalse);
  });

  test(
    'validates, enables and protects cash, expenses and income tabs',
    () async {
      await expectLater(service.enableWithPin('123'), throwsArgumentError);
      await expectLater(service.enableWithPin('12ab'), throwsArgumentError);
      await expectLater(service.enableWithPin('1234567'), throwsArgumentError);

      await service.enableWithPin('1234');

      expect(service.enabled, isTrue);
      expect(service.hasPin, isTrue);
      expect(service.protectsTab(4), isTrue);
      expect(service.protectsTab(5), isTrue);
      expect(service.protectsTab(6), isTrue);
      expect(service.protectsTab(0), isFalse);
      expect(service.protectsTab(7), isFalse);
      expect(service.verifyPin('1234'), isTrue);
      expect(service.verifyPin('0000'), isFalse);
      expect(service.verifyPin('123'), isFalse);
    },
  );

  test('stores a salted hash instead of the plain PIN', () async {
    await service.enableWithPin('987654');

    final prefs = await SharedPreferences.getInstance();
    final hash = prefs.getString('pin_hash');
    final salt = prefs.getString('pin_salt');
    expect(hash, isNotNull);
    expect(salt, isNotNull);
    expect(hash, isNot(contains('987654')));
    expect(salt, isNotEmpty);
  });

  test('persists the PIN and protection across reloads', () async {
    await service.enableWithPin('2468');
    await service.load();

    expect(service.enabled, isTrue);
    expect(service.verifyPin('2468'), isTrue);
    expect(service.protectsTab(5), isTrue);
  });

  test('keeps protected tabs unlocked only for the current session', () async {
    await service.enableWithPin('1234');

    expect(service.sessionUnlocked, isFalse);
    expect(service.locksTab(4), isTrue);
    expect(service.locksTab(5), isTrue);
    expect(service.locksTab(6), isTrue);

    service.unlockSession();
    expect(service.sessionUnlocked, isTrue);
    expect(service.locksTab(4), isFalse);
    expect(service.locksTab(5), isFalse);
    expect(service.locksTab(6), isFalse);
    expect(service.protectsTab(4), isTrue);

    await service.load();
    expect(service.sessionUnlocked, isFalse);
    expect(service.locksTab(4), isTrue);
    expect(service.locksTab(5), isTrue);
    expect(service.locksTab(6), isTrue);
  });

  test('resets the session unlock when the PIN changes', () async {
    await service.enableWithPin('1111');
    service.unlockSession();
    expect(service.locksTab(4), isFalse);

    await service.changePin('2222');
    expect(service.sessionUnlocked, isFalse);
    expect(service.locksTab(4), isTrue);

    service.unlockSession();
    await service.setEnabled(false);
    expect(service.sessionUnlocked, isFalse);
  });

  test('changes the PIN and can be toggled or removed', () async {
    await service.enableWithPin('1111');
    await service.changePin('2222');

    expect(service.verifyPin('1111'), isFalse);
    expect(service.verifyPin('2222'), isTrue);

    await service.setEnabled(false);
    expect(service.enabled, isFalse);
    expect(service.protectsTab(4), isFalse);
    expect(service.verifyPin('2222'), isTrue);

    await service.setEnabled(true);
    expect(service.protectsTab(4), isTrue);

    await service.clearPin();
    expect(service.enabled, isFalse);
    expect(service.hasPin, isFalse);
    expect(service.verifyPin('2222'), isFalse);

    await service.load();
    expect(service.enabled, isFalse);
  });
}
