import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Optional PIN protecting the cash, expenses and income tabs.
///
/// The PIN is stored as a salted SHA-256 hash in the local preferences; the
/// preference is shared between sessions and applies to the desktop app.
class PinSettingsService extends ChangeNotifier {
  PinSettingsService._();

  static final PinSettingsService instance = PinSettingsService._();

  static const _enabledKey = 'pin_enabled';
  static const _hashKey = 'pin_hash';
  static const _saltKey = 'pin_salt';

  /// Indexes of the main navigation tabs protected by the PIN.
  static const Set<int> protectedTabs = {4, 5, 6};

  static final RegExp _pinPattern = RegExp(r'^\d{4,6}$');

  bool _enabled = false;
  String? _hash;
  String? _salt;
  bool _loaded = false;
  bool _sessionUnlocked = false;

  bool get loaded => _loaded;

  /// Whether a PIN is configured and protection is enabled.
  bool get enabled => _enabled && _hash != null && _salt != null;

  bool get hasPin => _hash != null && _salt != null;

  /// Whether the PIN was already verified during this app session.
  bool get sessionUnlocked => _sessionUnlocked;

  static bool isValidPin(String pin) => _pinPattern.hasMatch(pin);

  /// Whether entering [tabIndex] requires the PIN.
  bool protectsTab(int tabIndex) => enabled && protectedTabs.contains(tabIndex);

  /// Whether entering [tabIndex] must still ask for the PIN this session.
  bool locksTab(int tabIndex) => protectsTab(tabIndex) && !_sessionUnlocked;

  /// Keeps protected tabs unlocked until the app restarts.
  void unlockSession() {
    if (!enabled || _sessionUnlocked) return;
    _sessionUnlocked = true;
    notifyListeners();
  }

  Future<void> load() async {
    _sessionUnlocked = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      _hash = prefs.getString(_hashKey);
      _salt = prefs.getString(_saltKey);
      _enabled =
          (prefs.getBool(_enabledKey) ?? false) &&
          _hash != null &&
          _salt != null;
    } catch (_) {
      _enabled = false;
      _hash = null;
      _salt = null;
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  /// Saves a PIN and turns protection on.
  Future<void> enableWithPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError.value(pin, 'pin', 'PIN must be 4 to 6 digits');
    }
    final salt = _generateSalt();
    final hash = _hashPin(pin, salt);
    _salt = salt;
    _hash = hash;
    _enabled = true;
    _sessionUnlocked = false;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_saltKey, salt);
      await prefs.setString(_hashKey, hash);
      await prefs.setBool(_enabledKey, true);
    } catch (_) {
      // The in-memory PIN still applies for this session.
    }
  }

  Future<void> changePin(String pin) => enableWithPin(pin);

  Future<void> setEnabled(bool value) async {
    if (value && !hasPin) {
      throw StateError('A PIN must be configured before enabling it');
    }
    if (_enabled == value) return;
    _enabled = value;
    _sessionUnlocked = false;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, value);
    } catch (_) {
      // The in-memory preference still applies for this session.
    }
  }

  /// Disables protection and removes the stored PIN.
  Future<void> clearPin() async {
    _enabled = false;
    _hash = null;
    _salt = null;
    _sessionUnlocked = false;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_enabledKey);
      await prefs.remove(_hashKey);
      await prefs.remove(_saltKey);
    } catch (_) {
      // The in-memory state still applies for this session.
    }
  }

  bool verifyPin(String pin) {
    final salt = _salt;
    final hash = _hash;
    if (salt == null || hash == null) return false;
    if (!isValidPin(pin)) return false;
    return _constantTimeEquals(_hashPin(pin, salt), hash);
  }

  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _hashPin(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
