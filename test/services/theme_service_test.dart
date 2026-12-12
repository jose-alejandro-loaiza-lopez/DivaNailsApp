import 'package:diva_nails/services/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('falls back when the stored color is corrupt', () async {
    SharedPreferences.setMockInitialValues({
      'seedColor': 'not-a-hex',
      'darkMode': true,
    });

    await ThemeService.instance.load();

    expect(ThemeService.instance.seedColor, Colors.pink);
    expect(ThemeService.instance.darkMode, isTrue);
  });
}
