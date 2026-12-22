import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/jumuah/jumuah_data.dart';
import 'package:muslim/features/prayer/schedule_service.dart';
import 'package:muslim/l10n/app_localizations_en.dart';
import 'package:muslim/ui/labels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final guide = parseJumuah(
    File('assets/data/jumuah.json').readAsStringSync(),
    expectedSha256: File('assets/data/jumuah.sha256').readAsStringSync(),
  );

  test('every section has sourced hadith; none is Daif in every grading', () {
    expect(guide.sections.map((s) => s.id), [
      'virtue',
      'prepare',
      'early',
      'khutbah',
      'hour',
      'salawat',
      'fasting',
    ]);
    for (final s in guide.sections) {
      expect(s.hadith, isNotEmpty, reason: s.id);
      for (final h in s.hadith) {
        expect(h.number, greaterThan(0));
        expect(h.arabic, isNotEmpty);
        if (h.grades.isNotEmpty) {
          expect(h.grades.every((g) => g.grade == 'Daif'), isFalse);
        }
      }
    }
  });

  test('the verse is the unchanged Tanzil text of 62:9 and 62:10', () {
    final lines = File('assets/data/quran-uthmani.txt').readAsLinesSync();
    for (final a in guide.verse.ayat) {
      expect(
        lines.firstWhere((l) => l.startsWith('62|${a.ayah}|')).split('|')[2],
        a.ar,
      );
    }
    expect(guide.verse.ayat.map((a) => a.ayah), [9, 10]);
  });

  test('a changed file fails its integrity check', () {
    expect(
      () => parseJumuah(
        '${File('assets/data/jumuah.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/jumuah.sha256').readAsStringSync(),
      ),
      throwsA(anything),
    );
  });

  test('on Friday, and only then, Dhuhr is called Jumu\'ah', () {
    final l = AppLocalizationsEn();
    final fri = DateTime(2026, 12, 18);
    final mon = DateTime(2026, 12, 14);
    expect(prayerLabelOn(l, Prayer.dhuhr, fri), "Jumu'ah");
    expect(prayerLabelOn(l, Prayer.dhuhr, mon), 'Dhuhr');
    expect(prayerLabelOn(l, Prayer.asr, fri), 'Asr');
    expect(prayerLabelOn(l, Prayer.dhuhr, null), 'Dhuhr');
  });

  test('ticks are per Friday, private, and start empty', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await JumuahChecklist.load('2026-12-18');
    expect(a.done, isEmpty);
    await a.toggle('prepare');
    expect((await JumuahChecklist.load('2026-12-18')).done, {'prepare'});
    expect((await JumuahChecklist.load('2026-12-25')).done, isEmpty);
    await a.toggle('prepare');
    expect((await JumuahChecklist.load('2026-12-18')).done, isEmpty);
  });
}
