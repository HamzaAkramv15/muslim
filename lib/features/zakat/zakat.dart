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
