import 'package:diva_nails/domain/services/number_to_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converts Spanish amounts to words', () {
    expect(numberToWordsEs(0), 'cero');
    expect(numberToWordsEs(1), 'uno');
    expect(numberToWordsEs(21), 'veintiuno');
    expect(numberToWordsEs(100), 'cien');
    expect(numberToWordsEs(101), 'ciento uno');
    expect(numberToWordsEs(1000), 'mil');
    expect(numberToWordsEs(21000), 'veintiún mil');
    expect(numberToWordsEs(31000), 'treinta y un mil');
    expect(numberToWordsEs(1000000), 'un millón');
    expect(numberToWordsEs(2000000), 'dos millones');
    expect(numberToWordsEs(1000000000), 'mil millones');
    expect(
      numberToWordsEs(1234567),
      'un millón doscientos treinta y cuatro mil quinientos sesenta y siete',
    );
  });

  test('writes Spanish currency amounts', () {
    expect(
      amountInWords(
        29000,
        locale: 'es',
        currencySingular: 'peso colombiano',
        currencyPlural: 'pesos colombianos',
      ),
      'doscientos noventa pesos colombianos',
    );
    expect(
      amountInWords(
        100,
        locale: 'es',
        currencySingular: 'peso colombiano',
        currencyPlural: 'pesos colombianos',
      ),
      'un peso colombiano',
    );
    expect(
      amountInWords(
        100000000,
        locale: 'es',
        currencySingular: 'peso colombiano',
        currencyPlural: 'pesos colombianos',
      ),
      'un millón de pesos colombianos',
    );
    expect(
      amountInWords(
        -150,
        locale: 'es',
        currencySingular: 'peso colombiano',
        currencyPlural: 'pesos colombianos',
      ),
      'menos un peso colombiano con 50/100',
    );
  });

  test('converts English amounts to words', () {
    expect(numberToWordsEn(0), 'zero');
    expect(numberToWordsEn(21), 'twenty-one');
    expect(numberToWordsEn(100), 'one hundred');
    expect(numberToWordsEn(1000), 'one thousand');
    expect(numberToWordsEn(21000), 'twenty-one thousand');
    expect(numberToWordsEn(1000000), 'one million');
    expect(
      amountInWords(
        123456,
        locale: 'en',
        currencySingular: 'Colombian peso',
        currencyPlural: 'Colombian pesos',
      ),
      'one thousand two hundred thirty-four Colombian pesos and 56/100',
    );
  });
}
