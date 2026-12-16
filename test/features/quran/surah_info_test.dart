import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/quran/quran_importer.dart';
import 'package:muslim/features/quran/surah_info.dart';

void main() {
  juzTests();
  juzOfTests();
  final xml = File('assets/data/quran-data.xml').readAsStringSync();
  final quran = importQuran(
    text: File('assets/data/quran-uthmani.txt').readAsStringSync(),
    expectedSha256: File('assets/data/quran-uthmani.sha256')
        .readAsStringSync()
        .trim(),
    ayahCountsBySurah: ayahCountsFromMetadataXml(xml),
  );

  test('reads 114 surahs with names and revelation type', () {
    final s = surahsFromMetadataXml(xml);
    expect(s.length, 114);
    expect(s.first.transliteration, 'Al-Faatiha');
    expect(s.first.meccan, isTrue);
    expect(s[1].ayat, 286);
    expect(s[1].meccan, isFalse);
    expect(s.every((e) => e.arabicName.isNotEmpty), isTrue);
  });

  test('basmala is split from ayah 1 for display only', () {
    final basmala = quran.first.text; // 1:1 is the basmala itself
    final a21 = quran.firstWhere((a) => a.surah == 2 && a.ayah == 1);
    final parts = splitBasmala(a21, basmala);
    expect(parts.basmala, basmala);
    expect(parts.rest, 'الٓمٓ');
    expect(
      '${parts.basmala} ${parts.rest}',
      a21.text,
      reason: 'splitting must lose nothing',
    );
  });

  test('surah 1 and surah 9 are never split; other ayat untouched', () {
    final basmala = quran.first.text;
    final a11 = quran.first;
    final a91 = quran.firstWhere((a) => a.surah == 9 && a.ayah == 1);
    final a22 = quran.firstWhere((a) => a.surah == 2 && a.ayah == 2);
    for (final a in [a11, a91, a22]) {
      final p = splitBasmala(a, basmala);
      expect(p.basmala, isNull);
      expect(p.rest, a.text);
    }
  });

  test(
    'every surah except 1 and 9 splits into a 4-word basmala and a rest',
    () {
      final basmala = quran.first.text;
      for (final a in quran.where((a) => a.ayah == 1)) {
        final p = splitBasmala(a, basmala);
        if (a.surah == 1 || a.surah == 9) {
          expect(p.basmala, isNull, reason: 'surah ${a.surah}');
        } else {
          expect(p.basmala, isNotNull, reason: 'surah ${a.surah}');
          expect(p.basmala!.split(' ').length, 4, reason: 'surah ${a.surah}');
          expect(p.rest, isNotEmpty, reason: 'surah ${a.surah}');
          expect(
            '${p.basmala} ${p.rest}',
            a.text,
            reason: 'surah ${a.surah} lost text',
          );
        }
      }
    },
  );

  test('surah 95 keeps the file\'s own spelling of the basmala', () {
    final basmala = quran.first.text;
    final a951 = quran.firstWhere((a) => a.surah == 95 && a.ayah == 1);
    final p = splitBasmala(a951, basmala);
    expect(p.basmala, isNot(basmala));
    expect(a951.text.startsWith(p.basmala!), isTrue);
  });
}

void juzTests() {
  test('30 juz starts are read from the metadata', () {
    final xml = File('assets/data/quran-data.xml').readAsStringSync();
    final juz = juzsFromMetadataXml(xml);
    expect(juz.length, 30);
    expect((juz.first.surah, juz.first.ayah), (1, 1));
    expect((juz[1].surah, juz[1].ayah), (2, 142));
    expect(juz.map((j) => j.number), List.generate(30, (i) => i + 1));
  });
}

void juzOfTests() {
  test('juzOf finds the juz containing a verse', () {
    final xml = File('assets/data/quran-data.xml').readAsStringSync();
    final juz = juzsFromMetadataXml(xml);
    expect(juzOf(juz, 1, 1), 1);
    expect(juzOf(juz, 2, 141), 1);
    expect(juzOf(juz, 2, 142), 2);
    expect(juzOf(juz, 2, 255), 3);
    expect(juzOf(juz, 114, 6), 30);
  });
}
