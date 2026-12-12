import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService extends ChangeNotifier {
  static final LocaleService instance = LocaleService._();
  LocaleService._();

  Locale _locale = const Locale('es');

  Locale get locale => _locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('locale') ?? 'es';
    _locale = Locale(code == 'en' ? 'en' : 'es');
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = Locale(locale.languageCode == 'en' ? 'en' : 'es');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', _locale.languageCode);
    notifyListeners();
  }
}
