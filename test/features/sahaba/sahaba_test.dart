import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/sahaba/sahaba_data.dart';
import 'package:muslim/features/stories/stories_data.dart';

void main() {
  final sahaba = parseSahaba(
    File('assets/data/sahaba.json').readAsStringSync(),
    expectedSha256: File('assets/data/sahaba.sha256').readAsStringSync(),
  );
  final book = parseStories(
    File('assets/data/sahaba_stories.json').readAsStringSync(),
    expectedSha256: File('assets/data/sahaba_stories.sha256')
        .readAsStringSync(),
  );

  test('companions have virtues and incidents, from the stated books only', () {
    expect(sahaba.people.length, greaterThan(30));
    final abuBakr = sahaba.people.firstWhere((p) => p.id == 'abubakr');
    expect(abuBakr.virtues, isNotEmpty);
    expect(abuBakr.incidents, isNotEmpty);
    for (final p in sahaba.people) {
      for (final h in [...p.virtues, ...p.incidents]) {
        expect(
          ['Bukhari', 'Muslim', 'Tirmidhi'].any(h.bookName.contains),
          isTrue,
          reason: '\${p.id} \${h.bookName}',
        );
        expect(h.arabic, isNotEmpty);
        expect(
          h.grades.isNotEmpty && h.grades.every((g) => g.grade == 'Daif'),
          isFalse,
        );
      }
    }
  });

  test('a hadith about Hamza in the virtues books really names him', () {
    final hamza = sahaba.people.firstWhere((p) => p.id == 'hamza');
    for (final h in hamza.virtues) {
      expect(h.english, contains('Hamza'));
    }
  });

  test(
    'the Companions book has sixty chapters between its preface and farewell',
    () {
      expect(book.chapters.length, 62);
      expect(book.chapters.first.id, 'light');
      expect(book.chapters.last.id, 'farewell');
      expect(book.chapters[1].title, "Mus'ab Ibn `Umair");
      for (final c in book.chapters) {
        expect(c.blocks, isNotEmpty, reason: c.id);
        for (final b in c.blocks) {
          expect(b.text, isNot(contains('gawaher.com')));
          expect(b.text, isNot(matches(RegExp(r'^Page \d+ of 255\$'))));
        }
      }
    },
  );

  test('verses cited by the book are placed and carry Arabic and English', () {
    final all = book.chapters.expand((c) => c.blocks).expand((b) => b.verses);
    expect(all, isNotEmpty);
    for (final v in all) {
      expect(v.arabic.length, v.to - v.from + 1);
      expect(v.english.length, v.arabic.length);
    }
  });

  test('chapters link to a companion page that exists', () {
    final ids = sahaba.people.map((p) => p.id).toSet();
    for (final c in book.chapters.where((c) => c.prophetId != null)) {
      expect(ids, contains(c.prophetId), reason: c.id);
    }
  });
}
