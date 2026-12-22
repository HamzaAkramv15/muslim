import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

class NameEntry {
  const NameEntry({
    required this.number,
    required this.arabic,
    required this.english,
    required this.meaning,
  });
  final int number;
  final String arabic, english, meaning;
}

/// The names exactly as ONE hadith gives them (Ibn Majah 3861), whole, in its
/// own order. The app does not pick ninety-nine of them: [count] and
/// [duplicates] state what the hadith contains. Built by tool/make_names.py.
class NamesList {
  const NamesList({
    required this.hadith,
    required this.names,
    required this.count,
    required this.duplicates,
  });
  final GuideHadith hadith;
  final List<NameEntry> names;
  final int count;
  final List<String> duplicates;
}

NamesList parseNames(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Names data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  return NamesList(
    hadith: GuideHadith.fromJson(root['hadith'] as Map<String, dynamic>),
    count: (root['count'] as num).toInt(),
    duplicates: [for (final d in root['duplicates'] as List) d as String],
    names: [
      for (final n in (root['names'] as List).cast<Map<String, dynamic>>())
        NameEntry(
          number: (n['n'] as num).toInt(),
          arabic: n['ar'] as String,
          english: n['en'] as String,
          meaning: n['meaning'] as String,
        ),
    ],
  );
}

Future<NamesList> loadNames(AssetBundle bundle) async => parseNames(
  await bundle.loadString('assets/data/names.json'),
  expectedSha256: await bundle.loadString('assets/data/names.sha256'),
);
