import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/khatm/khatm_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_services.dart';

void main() {
  late List<int> counts;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final s = await testServices();
    counts = [for (final x in s.surahs) x.ayat];
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  int ayatIn(AyahRange r) {
    var n = 0;
    for (var s = r.fromSurah; s <= r.toSurah; s++) {
      final from = s == r.fromSurah ? r.fromAyah : 1;
      final to = s == r.toSurah ? r.toAyah : counts[s - 1];
      n += to - from + 1;
    }
    return n;
  }

  for (final days in [1, 7, 30, 60, 100, 365]) {
    test('$days days cover all 6236 ayat exactly once, in order', () {
      expect(counts.length, 114);
      expect(counts.fold<int>(0, (a, b) => a + b), 6236);
      var total = 0;
      AyahRange? prev;
      for (var d = 0; d < days; d++) {
        final r = KhatmPlan.rangeFor(d, days, counts);
        total += ayatIn(r);
        if (prev == null) {
          expect(r.fromSurah, 1);
          expect(r.fromAyah, 1);
        } else {
          // Starts right after the previous range ended.
          final endsSurah = prev.toAyah == counts[prev.toSurah - 1];
          expect(r.fromSurah, endsSurah ? prev.toSurah + 1 : prev.toSurah);
          expect(r.fromAyah, endsSurah ? 1 : prev.toAyah + 1);
        }
        prev = r;
      }
      expect(total, 6236);
      expect(prev!.toSurah, 114);
      expect(prev.toAyah, counts[113]);
    });
  }

  test('days are within one ayah of equal length', () {
    final lens = [
      for (var d = 0; d < 30; d++) ayatIn(KhatmPlan.rangeFor(d, 30, counts)),
    ];
    expect(
      lens.reduce((a, b) => a > b ? a : b) -
          lens.reduce((a, b) => a < b ? a : b),
      lessThanOrEqualTo(1),
    );
  });

  test('day index follows the calendar and clamps to the plan', () {
    final p = KhatmPlan(start: '2026-12-10', days: 30);
    expect(p.dayIndex('2026-12-10'), 0);
    expect(p.dayIndex('2026-12-12'), 2);
    expect(p.dayIndex('2026-12-01'), 0);
    expect(p.dayIndex('2027-03-01'), 29);
  });

  test('plan survives save and load; bad data is ignored', () async {
    final p = KhatmPlan(start: '2026-12-10', days: 30, done: {0, 1, 5});
    await p.save();
    final back = (await KhatmPlan.load())!;
    expect(back.days, 30);
    expect(back.done, {0, 1, 5});
    SharedPreferences.setMockInitialValues({
      'khatm.plan.v1': '{"start":"x","days":0}',
    });
    expect(await KhatmPlan.load(), isNull);
    await KhatmPlan.clear();
    expect(await KhatmPlan.load(), isNull);
  });

  group('time, split, balance and catch-up', () {
    test('days from minutes a day and the reader\'s own pace', () {
      // 6236 ayat at 20 min x 5 ayat/min = 100 ayat a day -> 63 days.
      expect(
        KhatmPlan.daysForMinutes(
          totalAyat: 6236,
          minutesPerDay: 20,
          ayatPerMinute: 5,
        ),
        63,
      );
      expect(
        KhatmPlan.daysForMinutes(
          totalAyat: 6236,
          minutesPerDay: 1000,
          ayatPerMinute: 50,
        ),
        1,
      );
      expect(
        KhatmPlan.daysForMinutes(
          totalAyat: 6236,
          minutesPerDay: 1,
          ayatPerMinute: 0.1,
        ),
        365,
      );
    });

    test('a day splits into consecutive sittings with no gap or overlap', () {
      final day = KhatmPlan.rangeFor(3, 30, counts);
      for (final parts in [1, 2, 3, 5, 6]) {
        final sittings = KhatmPlan.splitDay(day, parts, counts);
        expect(sittings.length, parts);
        expect(sittings.first.fromSurah, day.fromSurah);
        expect(sittings.first.fromAyah, day.fromAyah);
        expect(sittings.last.toSurah, day.toSurah);
        expect(sittings.last.toAyah, day.toAyah);
        expect(sittings.map(ayatIn).reduce((a, b) => a + b), ayatIn(day));
      }
      // Fewer ayat than sittings: no empty sitting.
      expect(
        KhatmPlan.splitDay(const AyahRange(112, 1, 112, 2), 5, counts).length,
        2,
      );
    });

    test('balanced days cover everything once and even out the text', () {
      // Weight by position: every ayah weighs its ayah number plus 1, so the
      // early ayat of each surah are light and the late ones heavy.
      final weights = <int>[];
      for (final c in counts) {
        for (var a = 1; a <= c; a++) {
          weights.add(a % 7 + 1);
        }
      }
      var total = 0;
      AyahRange? prev;
      for (var d = 0; d < 40; d++) {
        final r = KhatmPlan.rangeForWeighted(d, 40, counts, weights);
        total += ayatIn(r);
        if (prev != null) {
          final endsSurah = prev.toAyah == counts[prev.toSurah - 1];
          expect(r.fromSurah, endsSurah ? prev.toSurah + 1 : prev.toSurah);
          expect(r.fromAyah, endsSurah ? 1 : prev.toAyah + 1);
        }
        prev = r;
      }
      expect(total, 6236);
      expect(prev!.toSurah, 114);
      expect(prev.toAyah, counts[113]);
    });

    test('catch-up shows the first unread day up to today, flags nothing', () {
      final p = KhatmPlan(start: '2026-12-10', days: 30, done: {0, 1});
      expect(p.focusDay('2026-12-15'), 2); // behind: day 3 is still next
      expect(p.focusDay('2026-12-11'), 1); // on schedule: today
      final ahead = KhatmPlan(start: '2026-12-10', days: 30, done: {0, 1, 2});
      expect(ahead.focusDay('2026-12-12'), 2); // all read up to today
    });

    test('new fields survive save and load; old plans still load', () async {
      final p = KhatmPlan(
        start: '2026-12-10',
        days: 63,
        minutesPerDay: 20,
        ayatPerMinute: 5,
        split: SplitMode.custom,
        customTimes: [300, 1200],
        byLength: true,
      );
      await p.save();
      final back = (await KhatmPlan.load())!;
      expect(back.minutesPerDay, 20);
      expect(back.ayatPerMinute, 5);
      expect(back.split, SplitMode.custom);
      expect(back.customTimes, [300, 1200]);
      expect(back.byLength, isTrue);
      SharedPreferences.setMockInitialValues({
        'khatm.plan.v1': '{"start":"2026-12-10","days":30,"done":[1]}',
      });
      final old = (await KhatmPlan.load())!;
      expect(old.split, SplitMode.single);
      expect(old.byLength, isFalse);
      expect(old.done, {1});
    });
  });
}
