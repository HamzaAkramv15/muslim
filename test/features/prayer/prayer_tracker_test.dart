import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/prayer/prayer_tracker.dart';
import 'package:muslim/features/prayer/schedule_service.dart';

void main() {
  late AppDatabase db;
  late PrayerTracker tracker;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    tracker = PrayerTracker(db);
  });
  tearDown(() => db.close());

  test('toggle marks and unmarks one prayer on one day', () async {
    const day = '2026-12-15';
    expect(await tracker.watchDay(day).first, isEmpty);
    await tracker.toggle(day, Prayer.fajr);
    await tracker.toggle(day, Prayer.asr);
    expect(await tracker.watchDay(day).first, {Prayer.fajr, Prayer.asr});
    await tracker.toggle(day, Prayer.fajr);
    expect(await tracker.watchDay(day).first, {Prayer.asr});
    expect(await tracker.watchDay('2026-12-16').first, isEmpty);
  });

  test('sunrise is not a prayer to track; nothing else is written', () async {
    await tracker.toggle('2026-12-15', Prayer.sunrise);
    expect(await db.select(db.prayerLog).get(), isEmpty);
    await tracker.toggle('2026-12-15', Prayer.dhuhr);
    final rows = await db.select(db.prayerLog).get();
    expect(rows.single.state, 'done'); // the app never writes 'missed'
  });

  test('watchMonth counts marks per day, only inside that month', () async {
    await tracker.toggle('2026-12-01', Prayer.fajr);
    await tracker.toggle('2026-12-01', Prayer.isha);
    await tracker.toggle('2026-12-09', Prayer.asr);
    await tracker.toggle('2026-11-30', Prayer.dhuhr);
    await tracker.toggle('2027-12-01', Prayer.dhuhr);
    expect(await tracker.watchMonth(2026, 12).first, {1: 2, 9: 1});
    expect(await tracker.watchMonth(2026, 10).first, isEmpty);
  });

  test('dayKey is zero padded', () {
    expect(PrayerTracker.dayKey(2026, 3, 5), '2026-03-05');
  });
}
