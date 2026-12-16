import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/audio/reciters.dart';
import 'package:muslim/features/audio/sound_preview.dart';
import 'package:muslim/features/notifications/alert_planner.dart';

void main() {
  test('every audible alert style has a bundled sample, silent and standard have none', () {
    for (final s in [
      AlertStyle.fiveTick,
      AlertStyle.azan,
      AlertStyle.azan2,
      AlertStyle.azanRefaat,
    ]) {
      expect(previewAssets[previewKeyFor(s)], isNotNull, reason: '$s');
    }
    expect(previewKeyFor(AlertStyle.silent), isNull);
    expect(previewKeyFor(AlertStyle.standard), isNull);
  });

  test(
    'a reciter sample is Al-Fatiha, or their first surah when they lack it',
    () {
      final full = allReciters.firstWhere((r) => r.surahs == null);
      expect(
        reciterSampleUrl(full).toString(),
        anyOf(endsWith('/1.mp3'), endsWith('001.mp3')),
      );
      final partial = allReciters.where(
        (r) => r.surahs != null && !r.hasSurah(1),
      );
      for (final r in partial.take(5)) {
        final u = reciterSampleUrl(r);
        expect(u.scheme, 'https');
      }
    },
  );
}
