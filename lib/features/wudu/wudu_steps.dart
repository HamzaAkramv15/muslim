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
  });
  final String id, titleEn, titleAr, bodyEn, bodyAr;
  final int number;
  final int? count;
  final List<GuideHadith> hadith;

  /// The step's illustration (owner-supplied, AI-generated mood art).
  String get image => 'assets/images/wudu/step$number.webp';
}

List<WuduStep> parseWuduSteps(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Wudu step data failed its integrity check.');
  }
  final steps = (jsonDecode(raw) as Map<String, dynamic>)['steps'] as List;
  return [
    for (final s in steps.cast<Map<String, dynamic>>())
      WuduStep(
        id: s['id'] as String,
        number: (s['n'] as num).toInt(),
        titleEn: s['titleEn'] as String,
        titleAr: s['titleAr'] as String,
        bodyEn: s['bodyEn'] as String,
        bodyAr: s['bodyAr'] as String,
        count: (s['count'] as num?)?.toInt(),
        hadith: [
          for (final h in (s['hadith'] as List).cast<Map<String, dynamic>>())
            GuideHadith.fromJson(h),
        ],
      ),
  ];
}

Future<List<WuduStep>> loadWuduSteps(AssetBundle bundle) async =>
    parseWuduSteps(
      await bundle.loadString('assets/data/wudu_steps.json'),
      expectedSha256: await bundle.loadString('assets/data/wudu_steps.sha256'),
    );
