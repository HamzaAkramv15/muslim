import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

class CompanionEntry {
  const CompanionEntry({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.virtues,
    required this.incidents,
  });
  final String id, nameEn, nameAr;

  /// Hadith from the books of virtues and merits that name the Companion.
  final List<GuideHadith> virtues;

  /// Hadith from the books of military expeditions that name the Companion:
  /// their stands and incidents (mawaqif).
  final List<GuideHadith> incidents;

  int get total => virtues.length + incidents.length;
}

/// Built by tool/make_sahaba.py. The group a hadith is in follows only from
/// the book it sits in; a hadith is listed only if his or her name is in both
/// its English and its Arabic text.
class SahabaData {
  const SahabaData(this.people);
  final List<CompanionEntry> people;
}

SahabaData parseSahaba(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Companions data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  final pool = <String, GuideHadith>{
    for (final e in (root['hadith'] as Map<String, dynamic>).entries)
      e.key: GuideHadith.fromJson(e.value as Map<String, dynamic>),
  };
  List<GuideHadith> pick(Object? keys) => [
    for (final k in (keys as List)) pool[k as String]!,
  ];
  return SahabaData([
    for (final p in (root['people'] as List).cast<Map<String, dynamic>>())
      CompanionEntry(
        id: p['id'] as String,
        nameEn: p['nameEn'] as String,
        nameAr: p['nameAr'] as String,
        virtues: pick(p['virtues']),
        incidents: pick(p['incidents']),
      ),
  ]);
}

Future<SahabaData> loadSahaba(AssetBundle bundle) async => parseSahaba(
  await bundle.loadString('assets/data/sahaba.json'),
  expectedSha256: await bundle.loadString('assets/data/sahaba.sha256'),
);
