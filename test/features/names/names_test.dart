import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/names/names_data.dart';

void main() {
  final list = parseNames(
    File('assets/data/names.json').readAsStringSync(),
    expectedSha256: File('assets/data/names.sha256').readAsStringSync(),
  );

  test(
    'the list is shown whole: 102 entries, repeats stated, none dropped',
    () {
      expect(list.count, 102);
      expect(list.names.length, 102);
      expect(list.names.map((n) => n.number), List.generate(102, (i) => i + 1));
      expect(list.duplicates.length, 2);
      for (final n in list.names) {
        expect(n.arabic, isNotEmpty);
        expect(n.english, isNotEmpty);
      }
    },
  );

  test('it is Ibn Majah 3861 and keeps all four gradings, Daif included', () {
    expect(list.hadith.number, 3861);
    expect(list.hadith.bookName, contains('Ibn Majah'));
    expect(list.hadith.grades.length, 4);
    expect(list.hadith.grades.map((g) => g.grade), contains('Daif'));
    expect(list.hadith.grades.map((g) => g.grade), contains('Sahih'));
  });

  test('every Arabic name appears in the hadith\'s own Arabic text', () {
    for (final n in list.names) {
      expect(list.hadith.arabic, contains(n.arabic), reason: '${n.number}');
    }
  });

  test('a changed file fails its integrity check', () {
    expect(
      () => parseNames(
        '${File('assets/data/names.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/names.sha256').readAsStringSync(),
      ),
      throwsA(anything),
    );
  });
}
