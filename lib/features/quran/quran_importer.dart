import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Thrown when Quran data fails an integrity check. Callers must show an
/// error and keep any previous valid dataset; partial data is never used.
class QuranImportError implements Exception {
  QuranImportError(this.message);
  final String message;
  @override
  String toString() => 'QuranImportError: $message';
}

class Ayah {
  const Ayah(this.surah, this.ayah, this.text);
  final int surah;
  final int ayah;
  final String text;
}

/// Source: registry id `tanzil-quran-uthmani` (text must stay unmodified).
const int totalAyatInQuran = 6236;
const int totalSurahs = 114;

String sha256Of(String text) => sha256.convert(utf8.encode(text)).toString();

/// Reads `<sura index=".." ayas="..">` from Tanzil's quran-data.xml
/// (registry id `tanzil-quran-metadata`).
Map<int, int> ayahCountsFromMetadataXml(String xml) {
  final re = RegExp(r'<sura\s+index="(\d+)"\s+ayas="(\d+)"');
  final out = <int, int>{};
  for (final m in re.allMatches(xml)) {
    out[int.parse(m.group(1)!)] = int.parse(m.group(2)!);
  }
  return out;
}

/// Parses and validates Tanzil `surah|ayah|text` lines. The text is returned
/// exactly as in the file.
List<Ayah> importQuran({
  required String text,
  required String expectedSha256,
  required Map<int, int> ayahCountsBySurah,
}) {
  if (sha256Of(text) != expectedSha256) {
    throw QuranImportError('checksum mismatch: file is not the pinned version');
  }
  if (ayahCountsBySurah.length != totalSurahs ||
      ayahCountsBySurah.values.fold<int>(0, (a, b) => a + b) !=
          totalAyatInQuran) {
    throw QuranImportError('reference counts are not 114 surahs / 6236 ayat');
  }
  final ayat = <Ayah>[];
  for (final line in const LineSplitter().convert(text)) {
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split('|');
    if (parts.length < 3) {
      throw QuranImportError('malformed line: $line');
    }
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    if (s == null || a == null) {
      throw QuranImportError('malformed numbers in line: $line');
    }
    ayat.add(Ayah(s, a, parts.sublist(2).join('|')));
  }
  final seen = <int, int>{};
  for (final a in ayat) {
    seen[a.surah] = (seen[a.surah] ?? 0) + 1;
  }
  for (var s = 1; s <= totalSurahs; s++) {
    final expected = ayahCountsBySurah[s];
    if (seen[s] != expected) {
      throw QuranImportError(
        'surah $s has ${seen[s] ?? 0} ayat, expected $expected',
      );
    }
  }
  var i = 0;
  for (var s = 1; s <= totalSurahs; s++) {
    for (var n = 1; n <= ayahCountsBySurah[s]!; n++, i++) {
      if (ayat[i].surah != s || ayat[i].ayah != n) {
        throw QuranImportError('surah $s ayah $n missing or out of order');
      }
    }
  }
  if (ayat.length != totalAyatInQuran) {
    throw QuranImportError(
      'expected $totalAyatInQuran ayat, got ${ayat.length}',
    );
  }
  return ayat;
}
