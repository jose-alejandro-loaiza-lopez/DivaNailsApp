import 'package:diva_nails/services/navigation_settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'defaults to bottom navigation and persists the selected position',
    () async {
      final service = NavigationSettingsService.instance;
      await service.load();
      expect(service.position, NavigationPosition.bottom);
      expect(service.isSide, isFalse);

      await service.setPosition(NavigationPosition.side);
      expect(service.position, NavigationPosition.side);
      expect(service.isSide, isTrue);

      await service.load();
      expect(service.position, NavigationPosition.side);

      await service.setPosition(NavigationPosition.bottom);
      expect(service.position, NavigationPosition.bottom);
    },
  );

  test('falls back to bottom for an unknown stored value', () async {
    SharedPreferences.setMockInitialValues({'navigation_position': 'unknown'});
    final service = NavigationSettingsService.instance;
    await service.load();
    expect(service.position, NavigationPosition.bottom);
  });
}
