import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/calendar/hijri_date.dart';
import 'package:muslim/features/prayer/fasting_days.dart';

void main() {
  final days = parseFastingDays(
    File('assets/data/fasting_days.json').readAsStringSync(),
    expectedSha256: File('assets/data/fasting_days.sha256').readAsStringSync(),
  );
  FastingDay day(String id) => days.firstWhere((d) => d.id == id);

  test('every day has a hadith with a book and number behind it', () {
    expect(days.map((d) => d.id), [
      'monday',
      'arafah',
      'ashura',
      'shawwal',
      'monthly',
      'dawud',
      'eid',
    ]);
    for (final d in days) {
      expect(d.hadith, isNotEmpty, reason: d.id);
      for (final h in [...d.hadith, ...d.dateSource]) {
        expect(h.number, greaterThan(0));
        expect(h.english, isNotEmpty);
        expect(h.arabic, isNotEmpty);
      }
    }
  });

  test('a day with a Hijri date has a hadith that gives that date', () {
    expect(day('arafah').dateSource, isNotEmpty);
    expect(day('ashura').dateSource, isNotEmpty);
    // Nothing is dated without a source: no date for monthly or Eid entries.
    expect(day('monthly').hijriDay, isNull);
    expect(day('eid').hijriDay, isNull);
  });

  test('white days and the fast of Dawud are backed by named hadith', () {
    final m = day('monthly').hadith.map((h) => '${h.bookName} ${h.number}');
    expect(m, containsAll(['Sunan Abu Dawud 2449', 'Jami At Tirmidhi 761']));
    expect(day('dawud').hadith, isNotEmpty);
    expect(nextOccurrence(day('dawud'), DateTime(2026, 12, 14)), isNull);
  });

  test('a changed file fails its integrity check', () {
    expect(
      () => parseFastingDays(
        File('assets/data/fasting_days.json').readAsStringSync() + ' ',
        expectedSha256: File('assets/data/fasting_days.sha256')
            .readAsStringSync(),
      ),
      throwsA(anything),
    );
  });

  test('next dates come from the calculated Hijri calendar', () {
    final from = DateTime(2026, 12, 14);
    final ashura = nextOccurrence(day('ashura'), from)!;
    expect(ashura.isBefore(from), isFalse);
    expect(hijriFor(ashura)!.month, 1);
    expect(hijriFor(ashura)!.day, 10);
    final arafah = nextOccurrence(day('arafah'), from)!;
    expect(hijriFor(arafah)!.month, 12);
    expect(hijriFor(arafah)!.day, 9);
    final monday = nextOccurrence(day('monday'), from)!;
    expect(monday, DateTime(2026, 12, 14)); // 14 Dec 2026 is a Monday
    expect(
      nextOccurrence(day('monday'), DateTime(2026, 12, 15)),
      DateTime(2026, 12, 21),
    );
    expect(nextOccurrence(day('monthly'), from), isNull);
    expect(nextOccurrence(day('eid'), from), isNull);
  });
}
