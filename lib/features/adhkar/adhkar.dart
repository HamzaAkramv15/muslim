import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

/// One adhkar or dua: a hadith that gives the words, with the builder's
/// one-line summary (unreviewed). [count] is set only when the hadith itself
/// states a number.
class Dhikr {
  const Dhikr({required this.id, required this.hadith, this.count});

  /// Stable key, e.g. `bukhari:6324`.
  final String id;
  final GuideHadith hadith;
  final int? count;
}

class QuranDhikr {
  const QuranDhikr({
    required this.surah,
    required this.from,
    required this.to,
    required this.titleEn,
    required this.titleAr,
    required this.hadithId,
  });
  final int surah, from, to;
  final String titleEn, titleAr;

  /// The [Dhikr.id] of the hadith that says to recite it.
  final String hadithId;
}

class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.items,
    required this.quran,
  });
  final String id, titleEn, titleAr;
  final List<Dhikr> items;
  final List<QuranDhikr> quran;
}

List<AdhkarCategory> parseAdhkar(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Adhkar data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  final quran = [
    for (final q in (root['quran'] as List).cast<Map<String, dynamic>>())
      (
        q['cat'] as String,
        QuranDhikr(
          surah: q['surah'] as int,
          from: q['from'] as int,
          to: q['to'] as int,
          titleEn: q['titleEn'] as String,
          titleAr: q['titleAr'] as String,
          hadithId:
              '${(q['hadith'] as Map)['book']}:${(q['hadith'] as Map)['n']}',
        ),
      ),
  ];
  return [
    for (final c in (root['categories'] as List).cast<Map<String, dynamic>>())
      AdhkarCategory(
        id: c['id'] as String,
        titleEn: c['titleEn'] as String,
        titleAr: c['titleAr'] as String,
        items: [
          for (final i in (c['items'] as List).cast<Map<String, dynamic>>())
            Dhikr(
              id: '${i['book']}:${i['n']}',
              hadith: GuideHadith.fromJson(i),
              count: (i['count'] as num?)?.toInt(),
            ),
        ],
        quran: [
          for (final (cat, q) in quran)
            if (cat == c['id']) q,
        ],
      ),
  ];
}

Future<List<AdhkarCategory>> loadAdhkar(
  AssetBundle bundle, {
  String name = 'adhkar',
}) async => parseAdhkar(
  await bundle.loadString('assets/data/$name.json'),
  expectedSha256: await bundle.loadString('assets/data/$name.sha256'),
);

/// Wudu and the voluntary prayers (same file format, same method).
Future<List<AdhkarCategory>> loadWorshipGuides(AssetBundle bundle) =>
    loadAdhkar(bundle, name: 'worship_guides');

/// The Sunnah-of-the-day pool: every adhkar hadith, in file order.
List<Dhikr> adhkarPool(List<AdhkarCategory> cats) => [
  for (final c in cats)
    if (c.id != 'friday') ...c.items,
];

/// One entry per calendar day, the same all day and on every device.
Dhikr dhikrOfTheDay(List<Dhikr> pool, DateTime localDate) {
  final days = DateTime.utc(
    localDate.year,
    localDate.month,
    localDate.day,
  ).difference(DateTime.utc(2026)).inDays;
  return pool[days % pool.length];
}

/// The daily pick has NOT been reviewed yet: the Home card says so.
const bool sunnahOfDayReviewed = false;
