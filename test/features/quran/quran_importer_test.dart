import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/quran/quran_importer.dart';

String _read(String p) => File(p).readAsStringSync();

void main() {
  final text = _read('assets/data/quran-uthmani.txt');
  final sha = _read('assets/data/quran-uthmani.sha256').trim();
  final counts = ayahCountsFromMetadataXml(_read('assets/data/quran-data.xml'));

  test('imports real file with 114 surahs and 6236 ayat', () {
    final ayat = importQuran(
      text: text,
      expectedSha256: sha,
      ayahCountsBySurah: counts,
    );
    expect(ayat.length, 6236);
    expect(ayat.map((a) => a.surah).toSet().length, 114);
    expect(ayat.first.surah, 1);
    expect(ayat.first.ayah, 1);
  });

  test('ayah counts equal metadata XML counts for every surah', () {
    final ayat = importQuran(
      text: text,
      expectedSha256: sha,
      ayahCountsBySurah: counts,
    );
    final bySurah = <int, int>{};
    for (final a in ayat) {
      bySurah[a.surah] = (bySurah[a.surah] ?? 0) + 1;
    }
    expect(bySurah, counts);
  });

  test('checksum mismatch throws QuranImportError', () {
    expect(
      () => importQuran(
        text: '${text}x',
        expectedSha256: sha,
        ayahCountsBySurah: counts,
      ),
      throwsA(isA<QuranImportError>()),
    );
  });

  test('removed ayah throws QuranImportError naming the surah', () {
    final lines = text.split('\n');
    final i = lines.indexWhere((l) => l.startsWith('2|10|'));
    final broken = [...lines]..removeAt(i);
    final brokenText = broken.join('\n');
    expect(
      () => importQuran(
        text: brokenText,
        expectedSha256: sha256Of(brokenText),
        ayahCountsBySurah: counts,
      ),
      throwsA(
        isA<QuranImportError>().having(
          (e) => e.message,
          'message',
          contains('surah 2'),
        ),
      ),
    );
  });
}
