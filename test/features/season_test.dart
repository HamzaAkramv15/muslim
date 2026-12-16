import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim/features/calendar/season.dart';

DateTime g(int y, int m, int d) => HijriCalendar().hijriToGregorian(y, m, d);

void main() {
  test('Ramadan is the whole 9th month and nothing outside it', () {
    for (final d in [1, 10, 29]) {
      expect(seasonFor(g(1448, 9, d)), Season.ramadan, reason: 'day $d');
    }
    expect(
      seasonFor(g(1448, 9, 1).subtract(const Duration(days: 1))),
      Season.none,
    );
    expect(
      seasonFor(g(1448, 10, 1).subtract(const Duration(days: 1))),
      Season.ramadan,
    );
  });

  test('Eid al-Fitr is 1 to 3 Shawwal only', () {
    expect(seasonFor(g(1448, 10, 1)), Season.eidFitr);
    expect(seasonFor(g(1448, 10, 3)), Season.eidFitr);
    expect(seasonFor(g(1448, 10, 4)), Season.none);
  });

  test('Pilgrims 1 to 9 Dhu al-Hijjah, Eid al-Adha 10 to 13, then normal', () {
    expect(seasonFor(g(1447, 12, 1)), Season.hajj);
    expect(seasonFor(g(1447, 12, 9)), Season.hajj);
    expect(seasonFor(g(1447, 12, 10)), Season.eidAdha);
    expect(seasonFor(g(1447, 12, 13)), Season.eidAdha);
    expect(seasonFor(g(1447, 12, 14)), Season.none);
  });

  test('ordinary months use the normal design', () {
    for (final m in [1, 2, 3, 4, 5, 6, 7, 8, 11]) {
      expect(seasonFor(g(1448, m, 15)), Season.none, reason: 'month $m');
    }
  });

  test(
    'every season has a scene, and only the pilgrims have a light background',
    () {
      for (final s in [
        Season.ramadan,
        Season.eidFitr,
        Season.eidAdha,
        Season.hajj,
      ]) {
        expect(s.scene, isNotNull);
        expect(s.background(dark: true), isNotNull);
      }
      expect(Season.hajj.background(dark: false), isNotNull);
      expect(Season.ramadan.background(dark: false), isNull);
      expect(Season.none.scene, isNull);
    },
  );
}
