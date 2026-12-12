import 'package:diva_nails/services/locale_service.dart';
import 'package:diva_nails/services/translation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await LocaleService.instance.setLocale(const Locale('es'));
  });

  test('translates exact validation and status messages', () async {
    await LocaleService.instance.setLocale(const Locale('en'));

    expect(
      TranslationService.instance.translate('Cliente guardado'),
      'Client saved',
    );
    expect(
      TranslationService.instance.translate('La ruta no existe'),
      'Path does not exist',
    );
  });

  test('translates dynamic integrity diagnostics', () async {
    await LocaleService.instance.setLocale(const Locale('en'));

    expect(
      TranslationService.instance.translate('2 citas con client_id huérfano'),
      '2 appointments with orphan client_id',
    );
    expect(
      TranslationService.instance.translate('1 citas con manicurista huérfana'),
      '1 appointments with orphan manicurist',
    );
    expect(
      TranslationService.instance.translate(
        '4 citas históricas tienen adicional negativo y deben corregirse '
        'antes de volver a guardarlas',
      ),
      '4 historical appointments have a negative additional charge and must '
      'be fixed before saving again',
    );
    expect(TranslationService.instance.translate('sin resultado'), 'no result');
  });

  test('keeps Spanish messages in the Spanish locale', () async {
    await LocaleService.instance.setLocale(const Locale('es'));

    expect(
      TranslationService.instance.translate('Cliente guardado'),
      'Cliente guardado',
    );
    expect(
      TranslationService.instance.translate('3 citas con client_id huérfano'),
      '3 citas con client_id huérfano',
    );
  });
}
