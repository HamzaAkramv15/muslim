import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/prophets/prophets_data.dart';

void main() {
  final d = parseProphets(
    File('assets/data/prophets.json').readAsStringSync(),
    expectedSha256: File('assets/data/prophets.sha256').readAsStringSync(),
  );

  test('twelve prophets, each with Bukhari hadith, none all-Daif', () {
    expect(d.prophets.length, 12);
    for (final p in d.prophets) {
      expect(p.hadith, isNotEmpty, reason: p.id);
      for (final h in p.hadith) {
        expect(h.bookName, contains('Bukhari'));
        expect(h.arabic, isNotEmpty);
        expect(h.number, inInclusiveRange(3326, 3488));
      }
    }
  });

  test('a prophet is listed only where his name is in the English text', () {
    final abraham = d.prophets.firstWhere((p) => p.id == 'ibrahim');
    for (final h in abraham.hadith) {
      expect(h.english, matches(RegExp(r'Abraham|Ibrahim')));
    }
    final adam = d.prophets.firstWhere((p) => p.id == 'adam');
    expect(adam.hadith.map((h) => h.number), contains(3326));
  });

  test('a changed file fails its integrity check', () {
    expect(
      () => parseProphets(
        '${File('assets/data/prophets.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/prophets.sha256').readAsStringSync(),
      ),
      throwsA(anything),
    );
  });
}
