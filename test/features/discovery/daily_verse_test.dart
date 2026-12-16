import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/discovery/daily_verse.dart';
import 'package:muslim/features/quran/quran_importer.dart';

void main() {
  final xml = File('assets/data/quran-data.xml').readAsStringSync();
  final counts = ayahCountsFromMetadataXml(xml);

  test('every curated reference is a real verse', () {
    for (final r in dailyVerseRefs) {
      expect(r.surah, inInclusiveRange(1, 114));
      expect(
        r.ayah,
        inInclusiveRange(1, counts[r.surah]!),
        reason: '${r.surah}:${r.ayah}',
      );
    }
  });

  test('the same day always gives the same verse and the list cycles', () {
    final d = DateTime(2026, 12, 14);
    expect(dailyVerseFor(d), dailyVerseFor(DateTime(2026, 12, 14, 23, 59)));
    expect(
      dailyVerseFor(d),
      dailyVerseFor(d.add(Duration(days: dailyVerseRefs.length))),
    );
    expect(
      dailyVerseFor(d),
      isNot(dailyVerseFor(d.add(const Duration(days: 1)))),
    );
  });

  test('about two months of different verses before any repeat, all short enough to read', () {
    expect(dailyVerseRefs.length, greaterThanOrEqualTo(55));
    expect(
      {for (final r in dailyVerseRefs) '${r.surah}:${r.ayah}'}.length,
      dailyVerseRefs.length,
      reason: 'no duplicates in the list',
    );
    final seen = <VerseRef>{};
    for (var d = 0; d < dailyVerseRefs.length; d++) {
      expect(
        seen.add(dailyVerseFor(DateTime(2026, 12, 1).add(Duration(days: d)))),
        isTrue,
      );
    }
    // Every verse is short enough for the Home card (checked against the real text).
    final lines = File('assets/data/quran-uthmani.txt').readAsLinesSync();
    for (final r in dailyVerseRefs) {
      final line = lines.firstWhere(
        (l) => l.startsWith('${r.surah}|${r.ayah}|'),
      );
      expect(
        line.length,
        lessThan(420),
        reason: '${r.surah}:${r.ayah} is too long for the card',
      );
    }
  });

  test('the list is marked as not yet reviewed', () {
    expect(dailyVerseSelectionReviewed, isFalse);
  });
}
