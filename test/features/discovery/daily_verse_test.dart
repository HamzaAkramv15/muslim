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
      expect(r.ayah, inInclusiveRange(1, counts[r.surah]!),
          reason: '${r.surah}:${r.ayah}');
    }
  });

  test('the same day always gives the same verse and the list cycles', () {
    final d = DateTime(2026, 12, 14);
    expect(dailyVerseFor(d), dailyVerseFor(DateTime(2026, 12, 14, 23, 59)));
    expect(dailyVerseFor(d),
        dailyVerseFor(d.add(Duration(days: dailyVerseRefs.length))));
    expect(dailyVerseFor(d), isNot(dailyVerseFor(d.add(const Duration(days: 1)))));
  });

  test('the list is marked as not yet reviewed', () {
    expect(dailyVerseSelectionReviewed, isFalse);
  });
}
