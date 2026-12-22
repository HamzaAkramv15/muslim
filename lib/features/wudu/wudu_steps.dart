import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

/// One step of wudu. Built by tool/make_wudu_steps.py: every step names the
/// hadith behind it; [count] is set only when that hadith's words give one.
class WuduStep {
  const WuduStep({
    required this.id,
    required this.number,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.hadith,
    this.count,
    this.inVerse = false,
  });
  final String id, titleEn, titleAr, bodyEn, bodyAr;
  final int number;
  final int? count;

  /// True when Quran 5:6 itself names this act (face, arms, head, feet).
  final bool inVerse;
  final List<GuideHadith> hadith;

  /// The step's illustration (owner-supplied, AI-generated mood art).
  String get image => 'assets/images/wudu/step$number.webp';
}

/// Quran 5:6, copied unchanged from the pinned Tanzil text, with the
/// bundled Saheeh International translation.
class WuduVerse {
  const WuduVerse({required this.arabic, required this.english});
  final String arabic, english;
}

class WuduGuide {
  const WuduGuide({
    required this.steps,
    required this.verse,
    required this.intention,
  });
  final List<WuduStep> steps;
  final WuduVerse verse;

  /// Bukhari 1, about intentions in general (not wudu in particular).
  final GuideHadith intention;
}

WuduGuide parseWuduGuide(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Wudu step data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  final steps = root['steps'] as List;
  return WuduGuide(
    verse: WuduVerse(
      arabic: (root['verse'] as Map)['ar'] as String,
      english: (root['verse'] as Map)['en'] as String,
    ),
    intention: GuideHadith.fromJson(root['intention'] as Map<String, dynamic>),
    steps: [
      for (final s in steps.cast<Map<String, dynamic>>())
        WuduStep(
          id: s['id'] as String,
          number: (s['n'] as num).toInt(),
          titleEn: s['titleEn'] as String,
          titleAr: s['titleAr'] as String,
          bodyEn: s['bodyEn'] as String,
          bodyAr: s['bodyAr'] as String,
          count: (s['count'] as num?)?.toInt(),
          inVerse: s['inVerse'] as bool? ?? false,
          hadith: [
            for (final h in (s['hadith'] as List).cast<Map<String, dynamic>>())
              GuideHadith.fromJson(h),
          ],
        ),
    ],
  );
}

Future<WuduGuide> loadWuduGuide(AssetBundle bundle) async => parseWuduGuide(
  await bundle.loadString('assets/data/wudu_steps.json'),
  expectedSha256: await bundle.loadString('assets/data/wudu_steps.sha256'),
);
