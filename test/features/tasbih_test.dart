import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/tasbih/tasbih_counter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starts at zero with the 33 preset', () async {
    final c = await TasbihCounter.load();
    expect(c.count, 0);
    expect(c.target, 33);
    expect(c.reached, isFalse);
  });

  test('tap counts, reports the target exactly once and persists', () async {
    final c = await TasbihCounter.load();
    await c.setTarget(3);
    expect(await c.tap(), isFalse);
    expect(await c.tap(), isFalse);
    expect(await c.tap(), isTrue);
    expect(c.reached, isTrue);
    expect(await c.tap(), isFalse); // past the target, no second signal
    final again = await TasbihCounter.load();
    expect(again.count, 4);
    expect(again.target, 3);
  });

  test(
    'reset clears the count but keeps the target; no target never completes',
    () async {
      final c = await TasbihCounter.load();
      await c.setTarget(0);
      for (var i = 0; i < 200; i++) {
        expect(await c.tap(), isFalse);
      }
      expect(c.progress, 0);
      await c.setTarget(100);
      await c.reset();
      expect(c.count, 0);
      expect(c.target, 100);
    },
  );
}
