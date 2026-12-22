import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

class ProphetEntry {
  const ProphetEntry({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.hadith,
  });
  final String id, nameEn, nameAr;
  final List<GuideHadith> hadith;
}

/// For each prophet, the hadith of Sahih al-Bukhari's Book of the Prophets
/// whose own English and Arabic text name him. Built by
/// tool/make_prophets.py. The app adds no story text of its own.
class ProphetsData {
  const ProphetsData(this.prophets);
  final List<ProphetEntry> prophets;
}

ProphetsData parseProphets(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Prophets data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  return ProphetsData([
    for (final p in (root['prophets'] as List).cast<Map<String, dynamic>>())
      ProphetEntry(
        id: p['id'] as String,
        nameEn: p['nameEn'] as String,
        nameAr: p['nameAr'] as String,
        hadith: [
          for (final h in (p['hadith'] as List).cast<Map<String, dynamic>>())
            GuideHadith.fromJson(h),
        ],
      ),
  ]);
}

Future<ProphetsData> loadProphets(AssetBundle bundle) async => parseProphets(
  await bundle.loadString('assets/data/prophets.json'),
  expectedSha256: await bundle.loadString('assets/data/prophets.sha256'),
);
