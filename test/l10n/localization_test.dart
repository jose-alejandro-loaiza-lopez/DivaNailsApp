import 'package:diva_nails/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads Spanish and English labels', () async {
    final es = await AppLocalizations.delegate.load(const Locale('es'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    expect(es.navAppointments, 'Registro');
    expect(en.navAppointments, 'Schedule');
    expect(en.commonRetry, 'Retry');
  });
}
