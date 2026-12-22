import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/adhkar/adhkar.dart';
import 'package:muslim/features/search/adhkar_search.dart';

void main() {
  final cats = parseAdhkar(
    File('assets/data/adhkar.json').readAsStringSync(),
    expectedSha256: File('assets/data/adhkar.sha256').readAsStringSync(),
  );

  test('an English query finds the travel dua and names its hadith', () {
    final hits = searchAdhkar(cats, 'travel');
    expect(hits, isNotEmpty);
    expect(hits.every((h) => h.dhikr.hadith.number > 0), isTrue);
  });

  test('an Arabic query ignores vowel marks and alef forms', () {
    final plain = searchAdhkar(cats, 'الخروج من البيت');
    final voweled = searchAdhkar(cats, 'اَلْخُرُوجِ مِنَ الْبَيْتِ');
    expect(plain, isNotEmpty);
    expect(plain.map((h) => h.dhikr.id), voweled.map((h) => h.dhikr.id));
  });

  test('a one-letter query and a nonsense query give nothing', () {
    expect(searchAdhkar(cats, 'a'), isEmpty);
    expect(searchAdhkar(cats, 'zzzqqq'), isEmpty);
  });
}
