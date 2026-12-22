import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/zakat/zakat.dart';

void main() {
  parseTests();
  test('worked examples from Abu Dawud 1573: 200 gives 5, 20 gives half', () {
    final silver = computeZakat(wealth: 200, minimum: 200, yearPassed: true);
    expect(silver.outcome, ZakatOutcome.due);
    expect(silver.amount, 5);
    final gold = computeZakat(wealth: 20, minimum: 20, yearPassed: true);
    expect(gold.amount, 0.5);
  });

  test('below the named amount nothing is due; so before a full year', () {
    expect(
      computeZakat(wealth: 199.99, minimum: 200, yearPassed: true).outcome,
      ZakatOutcome.belowMinimum,
    );
    expect(
      computeZakat(wealth: 5000, minimum: 200, yearPassed: false).outcome,
      ZakatOutcome.yearNotPassed,
    );
  });

  test('larger amounts keep the same proportion; amounts are to the cent', () {
    expect(
      computeZakat(wealth: 10000, minimum: 3000, yearPassed: true).amount,
      250,
    );
    expect(
      computeZakat(wealth: 3333.33, minimum: 3000, yearPassed: true).amount,
      83.33,
    );
  });

  test('items multiply quantity by value and add up; blanks add nothing', () {
    expect(
      totalOf(const [
        ZakatItem(quantity: 1, unitValue: 500), // cash
        ZakatItem(quantity: 85, unitValue: 60.5), // grams x price per gram
        ZakatItem(quantity: null, unitValue: 10),
        ZakatItem(quantity: -2, unitValue: 10),
      ]),
      5642.5,
    );
  });

  test('any three-letter code is accepted, anything else is not', () {
    expect(currencyCode(' yer '), 'YER');
    expect(currencyCode('USD'), 'USD');
    expect(currencyCode('US'), isNull);
    expect(currencyCode('US1'), isNull);
    expect(currencyCode(''), isNull);
  });

  test('missing or silly numbers ask for numbers', () {
    for (final r in [
      computeZakat(wealth: null, minimum: 200, yearPassed: true),
      computeZakat(wealth: 100, minimum: null, yearPassed: true),
      computeZakat(wealth: 100, minimum: 0, yearPassed: true),
      computeZakat(wealth: -5, minimum: 200, yearPassed: true),
    ]) {
      expect(r.outcome, ZakatOutcome.needNumbers);
    }
  });

  test('the hadith file is intact and names both amounts', () {
    final d = parseZakat(
      File('assets/data/zakat.json').readAsStringSync(),
      expectedSha256: File('assets/data/zakat.sha256').readAsStringSync(),
    );
    expect(d.hadith.map((h) => h.number), [1573, 1447]);
    expect(d.hadith.first.english, contains('twenty dinars'));
    expect(
      () => parseZakat(
        '${File('assets/data/zakat.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/zakat.sha256').readAsStringSync(),
      ),
      throwsA(anything),
    );
  });
}

void parseTests() {
  group('typed numbers', () {
    test('thousands commas, decimal commas, spaces and Arabic digits', () {
      expect(parseAmount('2,500,000'), 2500000);
      expect(parseAmount('2 500 000'), 2500000);
      expect(parseAmount('1,234.56'), 1234.56);
      expect(parseAmount('2,5'), 2.5);
      expect(parseAmount('٢٥٠٠'), 2500);
      expect(parseAmount('abc'), isNull);
      expect(parseAmount(''), isNull);
    });
    test('nisab from the price of a gram, and debts never go below zero', () {
      expect(nisabValue(silverNisabGrams, 2), 1190);
      expect(nisabValue(goldNisabGrams, null), isNull);
      expect(netOf(1000, 300), 700);
      expect(netOf(100, 300), 0);
    });
  });
}
