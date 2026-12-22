import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/stories/stories_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final book = parseStories(
    File('assets/data/stories.json').readAsStringSync(),
    expectedSha256: File('assets/data/stories.sha256').readAsStringSync(),
  );

  test('29 chapters from Adam to Muhammad, each with text', () {
    expect(book.chapters.length, 29);
    expect(book.chapters.first.id, 'adam');
    expect(book.chapters.last.id, 'muhammad');
    for (final c in book.chapters) {
      expect(c.blocks, isNotEmpty, reason: c.id);
      expect(c.wordCount, greaterThan(150), reason: c.id);
      expect(c.minutes, greaterThanOrEqualTo(1));
    }
  });

  test('the words are the book\'s own, unchanged (sample sentences)', () {
    final adam = book.chapters.first.blocks.map((b) => b.text).join('\n');
    expect(adam, contains('Allah taught Adam all the names of everything'));
    final muhammad = book.chapters.last.blocks;
    expect(
      muhammad.where((b) => b.isHeading).map((b) => b.text),
      contains("Muhammad's marriage to Khadijah"),
    );
    // the repeated site footer is not part of the text
    for (final c in book.chapters) {
      for (final b in c.blocks) {
        expect(b.text, isNot(contains('islambasics.com')));
      }
    }
  });

  test('Quran verses the book cites are placed after their paragraph', () {
    final adam = book.chapters.first.blocks.where((b) => b.verses.isNotEmpty);
    expect(adam, isNotEmpty);
    final first = adam.first.verses.first;
    expect(first.surah, 2);
    expect(first.from, 30);
    expect(first.english.length, first.arabic.length);
    final ismail = book.chapters.firstWhere((c) => c.id == 'ismail');
    expect(
      ismail.blocks.expand((b) => b.hadith).map((h) => h.number),
      contains(3364),
    );
  });

  test('prophets with a Bukhari page link to it', () {
    final linked = book.chapters
        .where((c) => c.prophetId != null)
        .map((c) => c.prophetId);
    expect(linked, containsAll(['adam', 'ibrahim', 'musa', 'isa', 'yusuf']));
  });

  test('a changed file fails its integrity check', () {
    expect(
      () => parseStories(
        '${File('assets/data/stories.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/stories.sha256').readAsStringSync(),
      ),
      throwsA(anything),
    );
  });

  test('read marks are kept per chapter on the device only', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await StoriesProgress.load();
    expect(p.read, isEmpty);
    await p.toggle('adam');
    expect((await StoriesProgress.load()).read, {'adam'});
    await p.toggle('adam');
    expect((await StoriesProgress.load()).read, isEmpty);
  });
}
