import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/audio/ayah_timings.dart';

void main() {
  // Real response from mp3quran.net for surah 112, reader 112 (Minshawi
  // murattal), reduced to the three fields used. Entry 0 is the lead-in.
  final spans = parseTimings(
    File('test/fixtures/timing_minshawi_112.json').readAsStringSync(),
  );

  test('lead-in entry is dropped and ayat 1..4 remain in order', () {
    expect(spans.map((s) => s.ayah), [1, 2, 3, 4]);
    expect(spans.first.startMs, 4823);
  });

  test('ayahAt finds the ayah being recited', () {
    expect(ayahAt(spans, 0), isNull); // lead-in
    expect(ayahAt(spans, 4823), 1);
    expect(ayahAt(spans, 8009), 1);
    expect(ayahAt(spans, 8010), 2);
    expect(ayahAt(spans, 14008), 3);
    expect(ayahAt(spans, 18696), 4);
    expect(ayahAt(spans, 18697), isNull); // after the last ayah
  });

  test('startOf gives the seek position for an ayah', () {
    expect(startOf(spans, 3), 10638);
    expect(startOf(spans, 9), isNull);
  });

  test('malformed rows are ignored, not guessed', () {
    final s = parseTimings(
      '[{"ayah":1,"start_time":5,"end_time":3},{"ayah":"x"},{"ayah":2,"start_time":1,"end_time":9}]',
    );
    expect(s.map((e) => e.ayah), [2]);
    expect(parseTimings('{"not":"a list"}'), isEmpty);
  });
}
