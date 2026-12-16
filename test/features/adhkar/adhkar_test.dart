import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/adhkar/adhkar.dart';
import 'package:muslim/features/adhkar/adhkar_tracker.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final cats = parseAdhkar(
    File('assets/data/adhkar.json').readAsStringSync(),
    expectedSha256: File('assets/data/adhkar.sha256').readAsStringSync(),
  );
  final all = [for (final c in cats) ...c.items];

  test('every adhkar is a hadith with book, number, Arabic and English', () {
    expect(all.length, greaterThan(20));
    for (final d in all) {
      expect(d.hadith.number, greaterThan(0), reason: d.id);
      expect(d.hadith.arabic, isNotEmpty, reason: d.id);
      expect(d.hadith.english, isNotEmpty, reason: d.id);
      expect(d.hadith.claimEn, isNotEmpty, reason: d.id);
      expect(d.hadith.claimAr, isNotEmpty, reason: d.id);
    }
  });

  test(
    'worship guides load with their integrity check and no weak-only entry',
    () {
      final g = parseAdhkar(
        File('assets/data/worship_guides.json').readAsStringSync(),
        expectedSha256: File('assets/data/worship_guides.sha256')
            .readAsStringSync(),
      );
      expect(g.map((c) => c.id), [
        'wudu',
        'duha',
        'tahajjud',
        'witr',
        'istikhara',
      ]);
      for (final c in g) {
        expect(c.items, isNotEmpty, reason: c.id);
        for (final d in c.items) {
          expect(d.hadith.english, isNotEmpty);
          if (d.hadith.grades.isNotEmpty) {
            expect(
              d.hadith.grades.every(
                (x) => x.grade.toLowerCase().startsWith('da'),
              ),
              isFalse,
            );
          }
        }
      }
    },
  );

  test('ids are unique', () {
    expect({for (final d in all) d.id}.length, all.length);
  });

  test('a count exists only where the hadith text states a number', () {
    final words = {
      3: ['three', 'thrice'],
      100: ['hundred'],
    };
    for (final d in all.where((d) => d.count != null)) {
      final text = d.hadith.english.toLowerCase();
      expect(
        words[d.count]!.any(text.contains),
        isTrue,
        reason: '${d.id} count ${d.count}',
      );
    }
    expect(all.where((d) => d.count != null), isNotEmpty);
  });

  test('no entry is kept when every grading it carries is weak', () {
    for (final d in all) {
      if (d.hadith.grades.isEmpty) continue;
      expect(
        d.hadith.grades.every((g) => g.grade.toLowerCase().startsWith('da')),
        isFalse,
        reason: d.id,
      );
    }
  });

  test('a collapsed card opens at a verbatim tail of the text', () {
    for (final d in all) {
      final h = d.hadith;
      if (h.showEn.isNotEmpty) {
        expect(h.english.endsWith(h.showEn), isTrue, reason: d.id);
      }
      if (h.showAr.isNotEmpty) {
        expect(h.arabic.endsWith(h.showAr), isTrue, reason: d.id);
      }
    }
  });

  test('Quran adhkar are paired with a hadith in the same file', () {
    final ids = {for (final d in all) d.id};
    final quran = [for (final c in cats) ...c.quran];
    expect(quran, isNotEmpty);
    for (final q in quran) {
      expect(ids, contains(q.hadithId));
    }
  });

  test(
    'the daily pick is stable for a day, moves on, and skips Friday items',
    () {
      final pool = adhkarPool(cats);
      expect(pool.any((d) => d.id == 'bukhari:877'), isFalse);
      final a = dhikrOfTheDay(pool, DateTime(2027, 3, 3));
      expect(dhikrOfTheDay(pool, DateTime(2027, 3, 3, 23, 59)).id, a.id);
      expect(dhikrOfTheDay(pool, DateTime(2027, 3, 4)).id, isNot(a.id));
    },
  );

  test('a changed file fails its integrity check', () {
    expect(
      () => parseAdhkar(
        '${File('assets/data/adhkar.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/adhkar.sha256').readAsStringSync(),
      ),
      throwsA(anything),
    );
  });

  group('private state', () {
    late AppDatabase db;
    late AdhkarTracker t;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      t = AdhkarTracker(db);
    });
    tearDown(() => db.close());

    test('stars toggle on and off', () async {
      await t.toggleFavourite('bukhari:6324');
      expect(await t.watchFavourites().first, {'bukhari:6324'});
      await t.toggleFavourite('bukhari:6324');
      expect(await t.watchFavourites().first, isEmpty);
    });

    test('said-today marks belong to one day only', () async {
      await t.toggleDone('bukhari:6324', '2027-03-03');
      expect(await t.watchDone('2027-03-03').first, {'bukhari:6324'});
      expect(await t.watchDone('2027-03-04').first, isEmpty);
    });
  });

  test('a version 2 database upgrades and keeps its fasting marks', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('CREATE TABLE fast_log (day TEXT NOT NULL PRIMARY KEY)');
          raw.execute("INSERT INTO fast_log (day) VALUES ('2027-02-14')");
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);
    final tracker = AdhkarTracker(db);
    await tracker.toggleFavourite('bukhari:142');
    expect(await tracker.watchFavourites().first, {'bukhari:142'});
    await tracker.toggleDone('bukhari:142', '2027-02-14');
    expect(await tracker.watchDone('2027-02-14').first, {'bukhari:142'});
    final rows = await db.select(db.fastLog).get();
    expect(rows.single.day, '2027-02-14');
  });
}
