import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the main navigation is rendered.
///
/// The preference is explicit: the selected position is always used, even if
/// the window is wide enough for the other layout.
enum NavigationPosition { bottom, side }

class NavigationSettingsService extends ChangeNotifier {
  NavigationSettingsService._();

  static final NavigationSettingsService instance =
      NavigationSettingsService._();

  static const _preferenceKey = 'navigation_position';

  NavigationPosition _position = NavigationPosition.bottom;
  bool _loaded = false;

  NavigationPosition get position => _position;
  bool get loaded => _loaded;
  bool get isSide => _position == NavigationPosition.side;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_preferenceKey);
      _position = value == NavigationPosition.side.name
          ? NavigationPosition.side
          : NavigationPosition.bottom;
    } catch (_) {
      _position = NavigationPosition.bottom;
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> setPosition(NavigationPosition value) async {
    if (_position == value) return;
    _position = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_preferenceKey, value.name);
    } catch (_) {
      // The in-memory preference still applies for this session.
    }
  }
}
