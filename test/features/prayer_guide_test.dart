import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/hadith/hadith_data.dart';
import 'package:muslim/features/prayer/prayer_guide.dart';

void main() {
  final raw = File('assets/data/prayer_guides.json').readAsStringSync();
  final sha = File('assets/data/prayer_guides.sha256').readAsStringSync();
  final guides = parsePrayerGuides(raw, expectedSha256: sha);

  test('all five prayers have a guide with sourced hadith', () {
    expect(guides.keys.toSet(), guidePrayers.toSet());
    for (final p in guidePrayers) {
      final g = guides[p]!;
      expect(g.sunnah, isNotEmpty, reason: p);
      expect(g.after, isNotEmpty, reason: p);
      for (final h in [...g.sunnah, ...g.recited, ...g.reminders, ...g.after]) {
        expect(h.english, isNotEmpty);
        expect(h.arabic, isNotEmpty);
        expect(h.number, greaterThan(0));
        expect(h.bookName, isNotEmpty);
      }
    }
  });

  test('key facts are backed by the right hadith text', () {
    final fajr = guides['fajr']!;
    expect(fajr.sunnah.any((h) => h.english.contains('better than this world')), isTrue);
    expect(fajr.recited.any((h) => h.english.contains('unbelievers') && h.english.contains('Allah is one')), isTrue);
    expect(guides['maghrib']!.recited.any((h) => h.english.contains('at-Tur')), isTrue);
    expect(guides['isha']!.recited.any((h) => h.english.contains('Fig and the Olive')), isTrue);
    expect(guides['asr']!.sunnah.any((h) => h.english.contains('four')), isTrue);
  });

  test('gradings carry the name of the authority', () {
    final graded = guides['asr']!.sunnah.expand((h) => h.grades).toList();
    expect(graded, isNotEmpty);
    expect(graded.every((g) => g.by.isNotEmpty && g.grade.isNotEmpty), isTrue);
  });

  test('a changed file is refused', () {
    expect(() => parsePrayerGuides(raw.replaceFirst('fajr', 'fajx'), expectedSha256: sha),
        throwsA(isA<HadithDataError>()));
  });
}
