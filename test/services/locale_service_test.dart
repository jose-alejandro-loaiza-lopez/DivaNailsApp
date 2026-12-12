import 'package:diva_nails/services/locale_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('persists the selected locale', () async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});

    await LocaleService.instance.load();
    expect(LocaleService.instance.locale.languageCode, 'en');

    await LocaleService.instance.setLocale(const Locale('es'));
    expect(LocaleService.instance.locale.languageCode, 'es');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('locale'), 'es');
  });
}
