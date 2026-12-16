import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/audio/reciters.dart';
import 'package:muslim/ui/reciter_picker.dart';

void main() {
  final cat = parseReciterCatalogue(
    File('assets/data/reciters_mp3quran.json').readAsStringSync(),
  );
  final all = [...reciters, ...cat];

  test('catalogue loads with unique ids and https servers', () {
    expect(cat.length, greaterThan(200));
    expect(all.map((r) => r.id).toSet().length, all.length);
    expect(
      cat.every(
        (r) => r.server!.startsWith('https://') && r.server!.endsWith('/'),
      ),
      isTrue,
    );
    expect(cat.every((r) => r.mode == ReciterMode.surahOnly), isTrue);
  });

  test('surah URL is server + three-digit surah number', () {
    final r = cat.firstWhere((e) => e.id == 'mq.112');
    expect(r.englishName, contains('Minshawi'));
    expect(
      surahUrl(r, 1).toString(),
      'https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/001.mp3',
    );
    expect(surahUrl(r, 114).toString().endsWith('/114.mp3'), isTrue);
  });

  test('a partial catalogue refuses surahs it does not have', () {
    final refat = cat.firstWhere((e) => e.englishName.contains('Refat'));
    expect(refat.surahs, isNotNull);
    expect(refat.surahs!.length, lessThan(114));
    final missing = [
      for (var s = 1; s <= 114; s++)
        if (!refat.hasSurah(s)) s,
    ].first;
    expect(() => surahUrl(refat, missing), throwsStateError);
    final has = refat.surahs!.first;
    expect(
      surahUrl(refat, has).toString(),
      endsWith('${has.toString().padLeft(3, '0')}.mp3'),
    );
  });

  test('the reciters the owner asked for are present', () {
    bool has(String q) =>
        all.any((r) => ReciterPickerScreenSearch.matches(r, q));
    for (final q in [
      'minshawi',
      'منشاوي',
      'tablaway',
      'refat',
      'dosari',
      'muaiqly',
      'abdul basit',
      'husary',
      'banna',
      'ayyub',
      'sudais',
      'shuraim',
      'alafasy',
    ]) {
      expect(has(q), isTrue, reason: q);
    }
  });

  test(
    'reciters not found in any checked source stay out (documented gaps)',
    () {
      bool has(String q) =>
          all.any((r) => ReciterPickerScreenSearch.matches(r, q));
      expect(has('naqshbandi'), isFalse);
      expect(has('hossam'), isFalse);
    },
  );

  test('spelling variants still find the reciter', () {
    bool has(String q) =>
        cat.any((r) => ReciterPickerScreenSearch.matches(r, q));
    for (final q in [
      'rifat',
      'refaat',
      'rifaat',
      'menshawi',
      'manshawy',
      'minshawy',
      'tablawi',
      'tablawy',
      'mohamed refat',
    ]) {
      expect(has(q), isTrue, reason: q);
    }
    expect(
      all.any((r) => ReciterPickerScreenSearch.matches(r, 'okely')),
      isTrue,
      reason: 'Maher el Okely',
    );
    expect(
      all.any((r) => ReciterPickerScreenSearch.matches(r, 'zzzzqqq')),
      isFalse,
    );
    // Short or vowel-only queries must not match everything.
    expect(
      all.where((r) => ReciterPickerScreenSearch.matches(r, 'ai')).length,
      lessThan(all.length ~/ 2),
    );
  });

  test('search ignores al/el, hyphens, case and Arabic marks', () {
    final m = cat.firstWhere((e) => e.id == 'mq.112');
    for (final q in ['el minshawi', 'Al-Minshawi', 'MINSHAWI', 'siddiq']) {
      expect(ReciterPickerScreenSearch.matches(m, q), isTrue, reason: q);
    }
    expect(ReciterPickerScreenSearch.matches(m, 'afasy'), isFalse);
  });
}
