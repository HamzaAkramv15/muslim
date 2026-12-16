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
}
