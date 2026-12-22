import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/stories/stories_data.dart';

StoriesBook _load(String name) => parseStories(
  File('assets/data/$name.json').readAsStringSync(),
  expectedSha256: File('assets/data/$name.sha256').readAsStringSync(),
);

final _arabicLetters = RegExp(r'[\u0621-\u064A]');

void main() {
  // each Arabic book: its English twin, and how many chapters it must cover
  const books = {
    'stories': 28,
    'sahaba_stories': 60,
    'caliphs_stories': 5,
    'women_stories': 34,
  };
  for (final e in books.entries) {
    group('Arabic edition of ${e.key}', () {
      final ar = _load('${e.key}_ar');
      final en = _load(e.key);
      test('has ${e.value} chapters, all with ids of the English book', () {
        expect(ar.chapters.length, e.value);
        final ids = en.chapters.map((c) => c.id).toSet();
        for (final c in ar.chapters) {
          expect(ids, contains(c.id));
        }
      });
      test('every chapter is real Arabic text', () {
        for (final c in ar.chapters) {
          expect(c.blocks, isNotEmpty, reason: c.id);
          final text = c.blocks.map((b) => b.text).join(' ');
          expect(c.wordCount, greaterThan(150), reason: c.id);
          final letters = _arabicLetters.allMatches(text).length;
          expect(letters / text.replaceAll(' ', '').length, greaterThan(0.7));
        }
      });
      test('names its source', () {
        expect(ar.via, startsWith('https://'));
        expect(ar.title, isNotEmpty);
      });
    });
  }

  test('a tampered Arabic file is refused', () {
    final raw = File('assets/data/stories_ar.json').readAsStringSync();
    expect(
      () => parseStories(
        raw.replaceFirst('آدم', 'آدمx'),
        expectedSha256: File('assets/data/stories_ar.sha256')
            .readAsStringSync(),
      ),
      throwsA(anything),
    );
  });
}
