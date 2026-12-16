import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/quran/surah_info.dart';

import '../../support/test_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('the end of a juz is the verse before the next juz starts', () async {
    final s = await testServices();
    final j = s.juzs, c = s.counts;
    // Juz 1 runs from 1:1 to 2:141 (juz 2 starts at 2:142).
    expect(juzEndOf(j, c, 1, 1), (2, 141));
    expect(juzEndOf(j, c, 2, 100), (2, 141));
    // Juz 2: 2:142 to 2:252.
    expect(juzEndOf(j, c, 2, 142), (2, 252));
    // Juz 30 ends at the last verse of the Quran.
    expect(juzEndOf(j, c, 114, 1), (114, 6));
    expect(juzEndOf(j, c, 78, 1), (114, 6));
    // Every verse's juz end lies at or after it.
    for (final a in s.quran.where((a) => a.ayah % 37 == 0)) {
      final e = juzEndOf(j, c, a.surah, a.ayah);
      expect(
        e.$1 > a.surah || (e.$1 == a.surah && e.$2 >= a.ayah),
        isTrue,
        reason: '${a.surah}:${a.ayah}',
      );
    }
  });
}
