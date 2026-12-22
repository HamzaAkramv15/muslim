import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/wudu/wudu_steps.dart';

void main() {
  final steps = parseWuduSteps(
    File('assets/data/wudu_steps.json').readAsStringSync(),
    expectedSha256: File('assets/data/wudu_steps.sha256').readAsStringSync(),
  );

  test('nine steps in order, each with a hadith and a picture file', () {
    expect(steps.map((s) => s.number), [1, 2, 3, 4, 5, 6, 7, 8, 9]);
    for (final s in steps) {
      expect(s.hadith, isNotEmpty, reason: s.id);
      expect(File(s.image).existsSync(), isTrue, reason: s.image);
      for (final h in s.hadith) {
        expect(h.number, greaterThan(0));
        expect(h.arabic, isNotEmpty);
        expect(h.english, isNotEmpty);
      }
    }
  });

  test('a count is shown only where the hadith words give it', () {
    final counts = {for (final s in steps) s.id: s.count};
    expect(counts['hands'], 3);
    expect(counts['face'], 3);
    expect(counts['arms'], 3);
    expect(counts['feet'], 3);
    for (final id in ['mouth', 'nose', 'head', 'ears', 'dua']) {
      expect(counts[id], isNull, reason: id);
    }
    // Every counted step's English hadith text says "three times".
    for (final s in steps.where((s) => s.count != null)) {
      expect(s.hadith.first.english.toLowerCase(), contains('three times'));
    }
  });

  test('no step hadith is graded Daif by every grader', () {
    for (final s in steps) {
      for (final h in s.hadith) {
        if (h.grades.isNotEmpty) {
          expect(h.grades.every((g) => g.grade == 'Daif'), isFalse,
              reason: '${s.id} ${h.number}');
        }
      }
    }
  });

  test('a changed file fails its integrity check', () {
    expect(
      () => parseWuduSteps(
        '${File('assets/data/wudu_steps.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/wudu_steps.sha256').readAsStringSync(),
      ),
      throwsA(anything),
    );
  });
}
