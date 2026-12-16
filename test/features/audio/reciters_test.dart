import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/audio/reciters.dart';
import 'package:muslim/features/quran/quran_importer.dart';

void main() {
  final counts = ayahCountsFromMetadataXml(
    File('assets/data/quran-data.xml').readAsStringSync(),
  );

  test('global ayah numbers run 1..6236', () {
    expect(globalAyahNumber(counts, 1, 1), 1);
    expect(globalAyahNumber(counts, 2, 1), 8);
    expect(globalAyahNumber(counts, 114, 6), 6236);
  });

  test('out-of-range ayah is rejected', () {
    expect(() => globalAyahNumber(counts, 1, 8), throwsRangeError);
    expect(() => globalAyahNumber(counts, 115, 1), throwsRangeError);
  });

  test('ayah URL uses the reciter bitrate and global number', () {
    final r = reciters.firstWhere((e) => e.id == 'ar.alafasy');
    expect(
      ayahUrl(r, counts, 2, 1).toString(),
      'https://cdn.islamic.network/quran/audio/128/ar.alafasy/8.mp3',
    );
  });

  test('surah URL for a surah-only reciter', () {
    final r = reciters.firstWhere((e) => e.id == 'ar.yasseraldossari');
    expect(r.mode, ReciterMode.surahOnly);
    expect(r.canHighlightAyah, isFalse);
    expect(
      surahUrl(r, 36).toString(),
      'https://cdn.islamic.network/quran/audio-surah/128/ar.yasseraldossari/36.mp3',
    );
  });

  test('verse-ayah URL for a surah-only reciter is refused', () {
    final r = reciters.firstWhere((e) => e.id == 'ar.yasseraldossari');
    expect(() => ayahUrl(r, counts, 1, 1), throwsStateError);
  });

  test('requested reciters are present and Refaat is explicitly absent', () {
    final names = reciters.map((e) => e.englishName).join('|');
    for (final n in [
      'Yasser',
      'Alafasy',
      'Sudais',
      'Shuraym',
      'Husary',
      'Maher',
      'Minshawi',
      'Abdul Basit',
    ]) {
      expect(names, contains(n));
    }
    expect(names.toLowerCase().contains('refaat'), isFalse);
  });

  test('every reciter cites the registry source', () {
    expect(reciters.every((r) => r.sourceId == 'alquran-cloud-audio'), isTrue);
  });
}
