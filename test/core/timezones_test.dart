import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/core/time/timezones.dart';

void main() {
  test('link zones that devices still report resolve', () {
    initTimeZones();
    for (final name in ['Europe/Oslo', 'Asia/Calcutta', 'Europe/Istanbul']) {
      expect(() => locationFor(name), returnsNormally, reason: name);
    }
  });

  test('unknown zone throws UnknownTimeZone, never a guess', () {
    initTimeZones();
    expect(() => locationFor('Mars/Olympus'), throwsA(isA<UnknownTimeZone>()));
  });
}
