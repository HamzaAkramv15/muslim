import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

/// Why a result is what it is. The app states no ruling: these are only the
/// two conditions the hadith (Abu Dawud 1573) names, a minimum amount and a
/// full year, applied to numbers the user typed.
enum ZakatOutcome { due, belowMinimum, yearNotPassed, needNumbers }

class ZakatResult {
  const ZakatResult(this.outcome, this.amount);
  final ZakatOutcome outcome;

  /// 2.5% of the wealth when [outcome] is [ZakatOutcome.due], else 0.
  final double amount;
}

/// Five parts in two hundred (5 dirhams on 200 dirhams, half a dinar on 20
/// dinars: both 2.5%). [minimum] is the value, in the user's own currency, of
/// the amount named in the hadith, typed by the user: the app does not convert
/// dinars or dirhams to money or grams.
ZakatResult computeZakat({
  required double? wealth,
  required double? minimum,
  required bool yearPassed,
}) {
  if (wealth == null || minimum == null || wealth < 0 || minimum <= 0) {
    return const ZakatResult(ZakatOutcome.needNumbers, 0);
  }
  if (wealth < minimum) return const ZakatResult(ZakatOutcome.belowMinimum, 0);
  if (!yearPassed) return const ZakatResult(ZakatOutcome.yearNotPassed, 0);
  return ZakatResult(ZakatOutcome.due, (wealth * 5 / 200 * 100).round() / 100);
}

/// One thing the user holds: how many, and what one is worth in the single
/// currency they chose. Cash is 1 x the amount; gold is grams x their price per
/// gram. The app knows no prices and no exchange rates: both come from the user.
class ZakatItem {
  const ZakatItem({this.quantity, this.unitValue});
  final double? quantity, unitValue;

  /// Null while either number is missing or negative.
  double? get value {
    final q = quantity, v = unitValue;
    if (q == null || v == null || q < 0 || v < 0) return null;
    return q * v;
  }
}

/// The sum of the items that are filled in. The user decides what to list: the
/// app does not say what counts as wealth.
double totalOf(Iterable<ZakatItem> items) =>
    items.fold(0.0, (a, i) => a + (i.value ?? 0));

/// A currency code as the user typed it: three letters, upper case, or null.
String? currencyCode(String raw) {
  final c = raw.trim().toUpperCase();
  return RegExp(r'^[A-Z]{3}$').hasMatch(c) ? c : null;
}

/// Gram weights of the nisab as Islam Q&A answer 64 gives them (20 mithqal of
/// gold = 85 g; 200 dirhams of silver = 595 g); the Islamweb summary of zakah
/// rulings calls both "approximately". The app has no prices: the user types the
/// price of a gram.
const goldNisabGrams = 85.0;
const silverNisabGrams = 595.0;

/// Value of the nisab: grams times the user's price per gram, or null.
double? nisabValue(double grams, double? pricePerGram) =>
    (pricePerGram == null || pricePerGram <= 0) ? null : grams * pricePerGram;

/// What is zakatable after subtracting debts the user expects to pay this year
/// (Islamweb, Summary of Zakah rulings). Never below zero.
double netOf(double total, double? debts) {
  final n = total - (debts ?? 0);
  return n < 0 ? 0 : n;
}

/// A number as people type it: Arabic-Indic digits, spaces, thousands commas
/// ("2,500,000"), or a decimal comma ("2,5"). Null when it is not a number.
double? parseAmount(String raw) {
  var t = raw.trim();
  if (t.isEmpty) return null;
  const ar = '٠١٢٣٤٥٦٧٨٩', fa = '۰۱۲۳۴۵۶۷۸۹';
  final b = StringBuffer();
  for (final r in t.runes) {
    final ch = String.fromCharCode(r);
    final i = ar.indexOf(ch), j = fa.indexOf(ch);
    if (i >= 0) {
      b.write(i);
    } else if (j >= 0) {
      b.write(j);
    } else if (ch == '٫') {
      b.write('.');
    } else if (ch == '٬') {
      b.write(',');
    } else if (ch.trim().isNotEmpty) {
      b.write(ch);
    }
  }
  t = b.toString();
  if (t.contains(',') && t.contains('.')) {
    t = t.replaceAll(',', '');
  } else if (t.contains(',')) {
    t = RegExp(r'^\d{1,3}(,\d{3})+$').hasMatch(t)
        ? t.replaceAll(',', '')
        : t.replaceAll(',', '.');
  }
  return double.tryParse(t);
}

class ZakatData {
  const ZakatData({required this.hadith});
  final List<GuideHadith> hadith;
}

ZakatData parseZakat(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Zakat data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  return ZakatData(
    hadith: [
      for (final h in (root['hadith'] as List).cast<Map<String, dynamic>>())
        GuideHadith.fromJson(h),
    ],
  );
}

Future<ZakatData> loadZakat(AssetBundle bundle) async => parseZakat(
  await bundle.loadString('assets/data/zakat.json'),
  expectedSha256: await bundle.loadString('assets/data/zakat.sha256'),
);
