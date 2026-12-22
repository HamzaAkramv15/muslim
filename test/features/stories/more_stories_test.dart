import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/stories/stories_data.dart';

StoriesBook _load(String name) => parseStories(
  File('assets/data/$name.json').readAsStringSync(),
  expectedSha256: File('assets/data/$name.sha256').readAsStringSync(),
);

void main() {
  group('Biographies of the Rightly-Guided Caliphs', () {
    final book = _load('caliphs_stories');
    test('the four caliphs and the fifth biography, each with text', () {
      expect(book.chapters.map((c) => c.id), [
        'abubakr',
        'umar',
        'uthman',
        'ali',
        'umar2',
      ]);
      for (final c in book.chapters) {
        expect(c.wordCount, greaterThan(5000), reason: c.id);
      }
    });
    test('the four caliphs link to their Companion pages', () {
      expect(book.chapters.take(4).map((c) => c.prophetId), [
        'abubakr',
        'umar',
        'uthman',
        'ali',
      ]);
      expect(book.chapters.last.prophetId, isNull);
    });
    test('the book\'s own outline is not repeated in the text', () {
      final first = book.chapters.first.blocks.map((b) => b.text).join('\n');
      expect(first, isNot(contains('Name and Lineage...')));
    });
    test('the edition line says the text is read by machine', () {
      expect(book.edition, contains('OCR'));
    });
  });

  group('Women Around the Messenger', () {
    final book = _load('women_stories');
    test('34 chapters in the book\'s four groups', () {
      expect(book.chapters.length, 34);
      expect(book.chapters.map((c) => c.group).toSet(), {
        'The Mothers',
        "The Prophet's Wives",
        'Women connected with the Messenger',
        "The Prophet's Daughters",
      });
      expect(book.chapters.first.id, 'aaminah');
      expect(book.chapters.last.id, 'faatimah');
    });
    test('verses the book cites are placed with Arabic and English', () {
      final verses = book.chapters
          .expand((c) => c.blocks)
          .expand((b) => b.verses)
          .toList();
      expect(verses.length, greaterThan(40));
      for (final v in verses) {
        expect(v.arabic, isNotEmpty);
        expect(v.english.length, v.arabic.length);
      }
    });
    test('Khadijah, Aisha and Fatimah link to Companion pages', () {
      final ids = book.chapters
          .where((c) => c.prophetId != null)
          .map((c) => c.prophetId);
      expect(ids, containsAll(['khadija', 'aisha', 'fatima']));
    });
  });
}
