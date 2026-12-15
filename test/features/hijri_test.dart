import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/calendar/hijri_date.dart';

void main() {
  test('Islamic new year 1447 falls around 26 June 2025 (within a day)', () {
    final d = hijriFor(DateTime(2025, 6, 26))!;
    expect(d.year, 1447);
    // Umm al-Qura vs sighting can differ by a day, so allow month 12 of 1446
    // on the 25th or the first days of Muharram 1447.
    final next = hijriFor(DateTime(2025, 6, 27))!;
    expect(next.year, 1447);
    expect(next.month, 1);
    expect(next.day, lessThanOrEqualTo(2));
  });

  test('consecutive Gregorian days give consecutive Hijri days', () {
    var prev = hijriFor(DateTime(2026, 11, 1))!;
    for (var i = 1; i < 120; i++) {
      final cur = hijriFor(DateTime(2026, 11, 1).add(Duration(days: i)))!;
      final sameMonth = cur.month == prev.month && cur.year == prev.year;
      if (sameMonth) {
        expect(cur.day, prev.day + 1);
      } else {
        expect(cur.day, 1);
        expect(prev.day, anyOf(29, 30));
      }
      prev = cur;
    }
  });

  test('outside the table the answer is null, never a wrong date', () {
    expect(hijriFor(DateTime(1500, 1, 1)), isNull);
    expect(hijriFor(DateTime(2500, 1, 1)), isNull);
  });

  test('labels use month names in English and Arabic', () {
    expect(hijriLabel(const HijriDay(1448, 7, 4), 'en'), '4 Rajab 1448');
    expect(hijriLabel(const HijriDay(1448, 9, 1), 'ar'), '1 رمضان 1448');
  });
}
