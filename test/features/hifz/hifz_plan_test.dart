import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/hifz/hifz_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  HifzPlan plan() => HifzPlan(
    surah: 2,
    fromAyah: 1,
    toAyah: 10,
    ayatPerDay: 4,
    start: '2026-12-01',
  );

  test('the range is cut into portions that cover every ayah once', () {
    final p = plan();
    expect(p.portions, 3);
    expect(
      [for (var i = 0; i < 3; i++) p.portion(i)],
      [(1, 4), (5, 8), (9, 10)],
    );
  });

  test('a learned portion comes back after 1, 3, 7, 14 and 30 days', () {
    final p = plan()..markLearned(0, DateTime(2026, 12, 1));
    expect(p.due(DateTime(2026, 12, 1)), isEmpty);
    expect(p.due(DateTime(2026, 12, 2)).map((e) => e.gap), [1]);
    expect(p.due(DateTime(2026, 12, 4)).map((e) => e.gap), [1, 3]);
    p.markReviewed(0, 1);
    expect(p.due(DateTime(2026, 12, 4)).map((e) => e.gap), [3]);
    // Missed days are not dropped: everything past due stays listed.
    expect(p.due(DateTime(2027, 2, 1)).map((e) => e.gap), [3, 7, 14, 30]);
  });

  test('next portion skips learned ones and ends when all are learned', () {
    final p = plan()..markLearned(0, DateTime(2026, 12, 1));
    expect(p.nextPortion, 1);
    p.markLearned(1, DateTime(2026, 12, 2));
    p.markLearned(2, DateTime(2026, 12, 3));
    expect(p.complete, isTrue);
  });

  test('it survives saving and loading; bad data gives no plan', () async {
    SharedPreferences.setMockInitialValues({});
    final p = plan()
      ..markLearned(0, DateTime(2026, 12, 1))
      ..markReviewed(0, 1);
    await p.save();
    final back = (await HifzPlan.load())!;
    expect(back.toJson(), p.toJson());
    SharedPreferences.setMockInitialValues({'hifz.plan.v1': '{"x":1}'});
    expect(await HifzPlan.load(), isNull);
  });
}
