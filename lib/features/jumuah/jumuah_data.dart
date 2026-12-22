import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

class JumuahSection {
  const JumuahSection({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.hadith,
  });
  final String id, titleEn, titleAr;
  final List<GuideHadith> hadith;
}

/// Quran 62:9-10 (Surat al-Jumu'ah), unchanged Tanzil text and the bundled
/// Saheeh International translation.
class JumuahVerse {
  const JumuahVerse({required this.ayat});
  final List<({int ayah, String ar, String en})> ayat;
}

class JumuahGuide {
  const JumuahGuide({required this.sections, required this.verse});
  final List<JumuahSection> sections;
  final JumuahVerse verse;
}

/// Built by tool/make_jumuah.py; every item names its hadith.
JumuahGuide parseJumuah(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Jumu\'ah data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  return JumuahGuide(
    verse: JumuahVerse(
      ayat: [
        for (final a
            in ((root['verse'] as Map)['ayat'] as List)
                .cast<Map<String, dynamic>>())
          (
            ayah: (a['ayah'] as num).toInt(),
            ar: a['ar'] as String,
            en: a['en'] as String,
          ),
      ],
    ),
    sections: [
      for (final s in (root['sections'] as List).cast<Map<String, dynamic>>())
        JumuahSection(
          id: s['id'] as String,
          titleEn: s['titleEn'] as String,
          titleAr: s['titleAr'] as String,
          hadith: [
            for (final h in (s['hadith'] as List).cast<Map<String, dynamic>>())
              GuideHadith.fromJson(h),
          ],
        ),
    ],
  );
}

Future<JumuahGuide> loadJumuah(AssetBundle bundle) async => parseJumuah(
  await bundle.loadString('assets/data/jumuah.json'),
  expectedSha256: await bundle.loadString('assets/data/jumuah.sha256'),
);

/// Private ticks for one Friday, kept on the device. No streaks, nothing is
/// recorded as missed, and the list starts empty each Friday.
class JumuahChecklist {
  JumuahChecklist(this.day, [Set<String>? done]) : done = done ?? <String>{};
  final String day; // yyyy-mm-dd
  final Set<String> done;

  /// The sections whose acts can be ticked (all are taken from the hadith).
  static const items = ['prepare', 'early', 'khutbah', 'salawat', 'hour'];

  static String _key(String day) => 'jumuah.check.$day';

  static Future<JumuahChecklist> load(
    String day, [
    SharedPreferences? prefs,
  ]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return JumuahChecklist(day, (p.getStringList(_key(day)) ?? []).toSet());
  }

  Future<void> toggle(String id, [SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    if (!done.remove(id)) done.add(id);
    await p.setStringList(_key(day), done.toList());
  }
}
