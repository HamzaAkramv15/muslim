import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/quran/quran_importer.dart';
import 'package:muslim/features/quran/surah_info.dart';
import 'package:muslim/features/quran/translation_importer.dart';
import 'package:muslim/features/search/quran_search.dart';

void main() {
  final xml = File('assets/data/quran-data.xml').readAsStringSync();
  final quran = importQuran(
    text: File('assets/data/quran-uthmani.txt').readAsStringSync(),
    expectedSha256: File('assets/data/quran-uthmani.sha256')
        .readAsStringSync()
        .trim(),
    ayahCountsBySurah: ayahCountsFromMetadataXml(xml),
  );
  final surahs = surahsFromMetadataXml(xml);
  final keys = {for (final a in quran) '${a.surah}:${a.ayah}'};
  final sahih = importTranslation(
    text: File('assets/data/translations/en.sahih.txt').readAsStringSync(),
    expectedVerseKeys: keys,
  );
  final search = QuranSearch(quran: quran, surahs: surahs);

  test('Arabic normalisation folds marks, alef, ya and ta marbuta', () {
    expect(normalizeArabic('ٱلْحَمْدُ لِلَّهِ'), 'الحمد لله');
    expect(normalizeArabic('الإخلاص'), normalizeArabic('الاخلاص'));
    expect(normalizeArabic('رَحْمَةٌ'), 'رحمه');
    expect(normalizeArabic('مُوسَىٰ'), 'موسي');
  });

  test('a verse reference jumps straight to that verse', () {
    final r = search.search('2:255', translations: [sahih]);
    expect(r.verses.first.surah, 2);
    expect(r.verses.first.ayah, 255);
  });

  test('surah names match in Latin and in Arabic with different spelling', () {
    expect(search.search('baqarah', translations: []).surahs.first.number, 2);
    expect(search.search('الاخلاص', translations: []).surahs.first.number, 112);
    expect(search.search('الإخلاص', translations: []).surahs.first.number, 112);
  });

  test('Arabic text search ignores diacritics', () {
    final r = search.search('الحمد لله رب العالمين', translations: []);
    expect(r.verses.any((v) => v.surah == 1 && v.ayah == 2), isTrue);
  });

  test('translation search is case-insensitive and names its source', () {
    final r = search.search('PATIENCE', translations: [sahih]);
    expect(r.verses, isNotEmpty);
    expect(r.verses.every((v) => v.sourceId == 'en.sahih'), isTrue);
    expect(r.verses.first.snippet.toLowerCase(), contains('patience'));
  });

  test('blank query returns nothing and limits are respected', () {
    expect(search.search('   ', translations: [sahih]).isEmpty, isTrue);
    expect(
      search.search('the', translations: [sahih], limit: 7).verses.length,
      lessThanOrEqualTo(7),
    );
  });
}
