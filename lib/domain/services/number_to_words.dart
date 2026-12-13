/// Converts integer amounts to words for the formal income certification.
///
/// Only Spanish and English are needed by the application. The Spanish branch
/// follows the long scale used in Colombia ("mil millones", "billón") and
/// applies the apocope required before "mil" and "millón" (veintiún mil,
/// treinta y un mil).
library;

const _esUnits = [
  'cero',
  'uno',
  'dos',
  'tres',
  'cuatro',
  'cinco',
  'seis',
  'siete',
  'ocho',
  'nueve',
  'diez',
  'once',
  'doce',
  'trece',
  'catorce',
  'quince',
  'dieciséis',
  'diecisiete',
  'dieciocho',
  'diecinueve',
];

const _esTwenties = [
  'veinte',
  'veintiuno',
  'veintidós',
  'veintitrés',
  'veinticuatro',
  'veinticinco',
  'veintiséis',
  'veintisiete',
  'veintiocho',
  'veintinueve',
];

const _esTens = [
  '',
  '',
  'veinte',
  'treinta',
  'cuarenta',
  'cincuenta',
  'sesenta',
  'setenta',
  'ochenta',
  'noventa',
];

const _esHundreds = [
  '',
  'ciento',
  'doscientos',
  'trescientos',
  'cuatrocientos',
  'quinientos',
  'seiscientos',
  'setecientos',
  'ochocientos',
  'novecientos',
];

const _enUnits = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];

const _enTens = [
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];

const _enScales = ['', 'thousand', 'million', 'billion', 'trillion'];

String numberToWords(int value, {required String locale}) {
  if (locale.startsWith('en')) return numberToWordsEn(value);
  return numberToWordsEs(value);
}

String numberToWordsEs(int value) {
  if (value == 0) return 'cero';
  if (value < 0) return 'menos ${numberToWordsEs(-value)}';
  return _esLarge(value);
}

String numberToWordsEn(int value) {
  if (value == 0) return 'zero';
  if (value < 0) return 'minus ${numberToWordsEn(-value)}';
  final parts = <String>[];
  var remaining = value;
  var scale = 0;
  while (remaining > 0) {
    final group = remaining % 1000;
    if (group != 0) {
      final words = _enBelow1000(group);
      parts.insert(0, scale == 0 ? words : '$words ${_enScales[scale]}');
    }
    remaining ~/= 1000;
    scale++;
  }
  return parts.join(' ');
}

String amountInWords(
  int cents, {
  required String locale,
  required String currencySingular,
  required String currencyPlural,
}) {
  final absolute = cents.abs();
  final whole = absolute ~/ 100;
  final fraction = absolute % 100;
  final english = locale.startsWith('en');
  var words = numberToWords(whole, locale: locale);
  if (!english && whole > 0) words = _esApocope(words);
  final unit = whole == 1 ? currencySingular : currencyPlural;
  final minus = cents < 0 ? (english ? 'minus ' : 'menos ') : '';
  String result;
  if (whole == 0) {
    result = '$minus${numberToWords(0, locale: locale)} $currencyPlural';
  } else if (english) {
    result = '$minus$words $unit';
  } else {
    final connector =
        words == 'un millón' ||
            words.endsWith(' millones') ||
            words.endsWith(' mil millones') ||
            words == 'un billón' ||
            words.endsWith(' billones')
        ? ' de '
        : ' ';
    result = '$minus$words$connector$unit';
  }
  if (fraction > 0) {
    result += english ? ' and $fraction/100' : ' con $fraction/100';
  }
  return result;
}

String _esLarge(int value) {
  if (value < 1_000_000) return _esThousands(value);
  if (value < 1_000_000_000) {
    final millions = value ~/ 1_000_000;
    final rest = value % 1_000_000;
    final prefix = millions == 1
        ? 'un millón'
        : '${_esApocope(_esThousands(millions))} millones';
    return rest == 0 ? prefix : '$prefix ${_esThousands(rest)}';
  }
  if (value < 1_000_000_000_000) {
    final billions = value ~/ 1_000_000_000;
    final rest = value % 1_000_000_000;
    final prefix = billions == 1
        ? 'mil millones'
        : '${_esApocope(_esThousands(billions))} mil millones';
    return rest == 0 ? prefix : '$prefix ${_esThousands(rest)}';
  }
  final trillions = value ~/ 1_000_000_000_000;
  final rest = value % 1_000_000_000_000;
  final prefix = trillions == 1
      ? 'un billón'
      : '${_esApocope(_esThousands(trillions))} billones';
  return rest == 0 ? prefix : '$prefix ${_esLarge(rest)}';
}

String _esThousands(int value) {
  if (value < 1000) return _esBelow1000(value);
  final thousands = value ~/ 1000;
  final rest = value % 1000;
  final prefix = thousands == 1
      ? 'mil'
      : '${_esApocope(_esBelow1000(thousands))} mil';
  return rest == 0 ? prefix : '$prefix ${_esBelow1000(rest)}';
}

String _esBelow1000(int value) {
  if (value < 100) return _esBelow100(value);
  if (value == 100) return 'cien';
  final hundreds = value ~/ 100;
  final rest = value % 100;
  return rest == 0
      ? _esHundreds[hundreds]
      : '${_esHundreds[hundreds]} ${_esBelow100(rest)}';
}

String _esBelow100(int value) {
  if (value < 20) return _esUnits[value];
  if (value < 30) return _esTwenties[value - 20];
  final tens = value ~/ 10;
  final unit = value % 10;
  return unit == 0 ? _esTens[tens] : '${_esTens[tens]} y ${_esUnits[unit]}';
}

String _esApocope(String words) {
  if (words == 'uno') return 'un';
  if (words.endsWith('veintiuno')) {
    return '${words.substring(0, words.length - 3)}ún';
  }
  if (words.endsWith(' y uno')) {
    return '${words.substring(0, words.length - 3)}un';
  }
  return words;
}

String _enBelow1000(int value) {
  if (value < 100) return _enBelow100(value);
  final hundreds = value ~/ 100;
  final rest = value % 100;
  final prefix = '${_enUnits[hundreds]} hundred';
  return rest == 0 ? prefix : '$prefix ${_enBelow100(rest)}';
}

String _enBelow100(int value) {
  if (value < 20) return _enUnits[value];
  final tens = value ~/ 10;
  final unit = value % 10;
  return unit == 0 ? _enTens[tens] : '${_enTens[tens]}-${_enUnits[unit]}';
}
