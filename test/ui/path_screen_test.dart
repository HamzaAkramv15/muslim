import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/ui/path_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('path progress is remembered on the device and can be undone', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await PathProgress.load();
    expect(p.done, isEmpty);
    await p.toggle('wudu');
    await p.toggle('zakat');
    expect((await PathProgress.load()).done, {'wudu', 'zakat'});
    await p.toggle('wudu');
    expect((await PathProgress.load()).done, {'zakat'});
  });

  test('the path has ten distinct steps', () {
    expect(pathSteps.length, 10);
    expect(pathSteps.map((s) => s.id).toSet().length, 10);
  });
}
