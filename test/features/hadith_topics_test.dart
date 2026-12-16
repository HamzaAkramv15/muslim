import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/hadith/hadith_data.dart';
import 'package:muslim/features/hadith/topics.dart';

HadithBook bundled(String id) => parseMergedBook(
  File('assets/data/hadith/$id.json').readAsStringSync(),
  expectedSha256: File('assets/data/hadith/$id.sha256').readAsStringSync(),
);

void main() {
  final books = [bundled('nawawi'), bundled('qudsi'), bundled('dehlawi')];

  test('every topic has an English and Arabic name and search words', () {
    final ids = <String>{};
    for (final t in hadithTopics) {
      expect(ids.add(t.id), isTrue, reason: 'duplicate ${t.id}');
      expect(t.en, isNotEmpty);
      expect(RegExp(r'[؀-ۿ]').hasMatch(t.ar), isTrue);
      expect(t.words, isNotEmpty);
    }
    expect(hadithTopics.length, greaterThanOrEqualTo(15));
  });

  test('whole words only: "sad" never matches inside "Saad"', () {
    final r = scoreText('Narrated Saad bin Abi Waqqas', '', ['sad'], const []);
    expect(r.score, 0);
    expect(scoreText('He felt sad.', '', ['sad'], const []).score, 1);
  });

  test('phrases outrank single words and chapter titles add weight', () {
    final a = scoreText(
      'Do not become angry',
      '',
      ['angry'],
      ['do not become angry'],
    );
    final b = scoreText('He was angry', '', ['angry'], ['do not become angry']);
    expect(a.score, greaterThan(b.score));
    final c = scoreText('Cleanliness is half of faith', 'purification', [
      'purification',
    ], const []);
    expect(c.score, 1);
  });

  test(
    'topic search finds real hadith in the bundled books, each with a reason',
    () {
      for (final id in ['mercy', 'knowledge', 'forgive']) {
        final t = hadithTopics.firstWhere((t) => t.id == id);
        final hits = searchTopic(books, t);
        expect(hits, isNotEmpty, reason: id);
        for (final h in hits) {
          expect(h.matched, isNotEmpty);
          expect(
            h.entry.english.toLowerCase(),
            anyOf([for (final m in h.matched) contains(m)]),
          );
        }
        // Sorted best first.
        for (var i = 1; i < hits.length; i++) {
          expect(hits[i - 1].score, greaterThanOrEqualTo(hits[i].score));
        }
      }
    },
  );

  test('typed queries become words of three letters or more', () {
    expect(queryWords('I am sad, and the poor!'), ['sad', 'poor']);
    expect(queryWords('a b'), isEmpty);
  });
}
