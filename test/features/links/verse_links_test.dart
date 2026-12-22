import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/adhkar/adhkar.dart';
import 'package:muslim/features/links/verse_links.dart';

void main() {
  final cats = parseAdhkar(
    File('assets/data/adhkar.json').readAsStringSync(),
    expectedSha256: File('assets/data/adhkar.sha256').readAsStringSync(),
  );
  final links = buildVerseLinks(cats);

  test(
    'Ayat al-Kursi and the end of al-Baqara link to the hadith that names them',
    () {
      expect(visibleLinksFor(links, 2, 255).map((l) => l.hadithId), [
        'bukhari:5010',
      ]);
      expect(visibleLinksFor(links, 2, 286).map((l) => l.hadithId), [
        'bukhari:5009',
      ]);
      expect(visibleLinksFor(links, 2, 254), isEmpty);
      expect(visibleLinksFor(links, 1, 1), isEmpty);
    },
  );

  test('every link has a source, a class and an unreviewed status', () {
    for (final l in links) {
      expect(l.sourceId, isNotEmpty);
      expect(l.provenanceClass, 'established');
      expect(l.reviewStatus, 'unreviewed');
      expect(l.hadith.number, greaterThan(0));
    }
  });

  test('a suggested link is kept but never shown', () {
    final base = links.first;
    final hidden = VerseLink(
      surah: base.surah,
      from: base.from,
      to: base.to,
      hadithId: 'x:1',
      hadith: base.hadith,
      type: 'thematic',
      provenanceClass: 'suggested',
    );
    expect(visibleLinksFor([hidden], base.surah, base.from), isEmpty);
  });
}
