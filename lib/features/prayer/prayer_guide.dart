import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';

/// One hadith shown in a prayer guide: the text, where it comes from and who
/// graded it, copied from the hadith dataset by tool/make_prayer_guides.py.
class GuideHadith {
  const GuideHadith({
    required this.bookName,
    required this.bookNameAr,
    required this.number,
    required this.arabic,
    required this.english,
    required this.grades,
    required this.claimEn,
    required this.claimAr,
    this.showEn = '',
    this.showAr = '',
  });
  final String bookName, bookNameAr, arabic, english, claimEn, claimAr;

  /// Verbatim tail of the text that a collapsed card opens at (the words that
  /// matter rather than the chain of narrators). Empty: the card opens at the
  /// start. The full text is always one tap away.
  final String showEn, showAr;
  final int number;
  final List<HadithGrade> grades;

  factory GuideHadith.fromJson(Map<String, dynamic> j) => GuideHadith(
    bookName: j['bookName'] as String,
    bookNameAr: j['bookNameAr'] as String,
    number: (j['n'] as num).toInt(),
    arabic: j['ar'] as String,
    english: j['en'] as String,
    claimEn: j['claimEn'] as String,
    claimAr: j['claimAr'] as String,
    showEn: (j['showEn'] as String?) ?? '',
    showAr: (j['showAr'] as String?) ?? '',
    grades: [
      for (final g in (j['grades'] as List).cast<Map<String, dynamic>>())
        HadithGrade(g['by'] as String, g['grade'] as String),
    ],
  );
}

class PrayerGuide {
  const PrayerGuide({
    required this.sunnah,
    required this.recited,
    required this.reminders,
    required this.after,
  });
  final List<GuideHadith> sunnah, recited, reminders, after;
}

const guidePrayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

Map<String, PrayerGuide> parsePrayerGuides(
  String raw, {
  required String expectedSha256,
}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Prayer guide data failed its integrity check.');
  }
  GuideHadith h(Map<String, dynamic> j) => GuideHadith.fromJson(j);
  List<GuideHadith> list(Object? x) => [
    for (final e in (x as List).cast<Map<String, dynamic>>()) h(e),
  ];
  final prayers =
      (jsonDecode(raw) as Map<String, dynamic>)['prayers']
          as Map<String, dynamic>;
  return {
    for (final e in prayers.entries)
      e.key: PrayerGuide(
        sunnah: list(e.value['sunnah']),
        recited: list(e.value['recited']),
        reminders: list(e.value['reminder']),
        after: list(e.value['after']),
      ),
  };
}

Future<Map<String, PrayerGuide>>? _cachedGuides;

/// Loaded once and kept: the second guide you open appears instantly.
Future<Map<String, PrayerGuide>> loadPrayerGuides(AssetBundle bundle) =>
    _cachedGuides ??= () async {
      return parsePrayerGuides(
        await bundle.loadString('assets/data/prayer_guides.json'),
        expectedSha256: await bundle.loadString(
          'assets/data/prayer_guides.sha256',
        ),
      );
    }();
