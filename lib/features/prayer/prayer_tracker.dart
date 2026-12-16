import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import 'schedule_service.dart';

/// Private prayer tracking: the user can mark a prayer as prayed. Nothing is
/// counted against them (no "missed" state is ever written by the app), there
/// are no streaks, and the data never leaves the device.
class PrayerTracker {
  PrayerTracker(this._db);
  final AppDatabase _db;

  static const tracked = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  static String dayKey(int year, int month, int day) =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  Stream<Set<Prayer>> watchDay(String day) {
    return (_db.select(
      _db.prayerLog,
    )..where((r) => r.day.equals(day) & r.state.equals('done'))).watch().map(
      (rows) => {
        for (final r in rows)
          for (final p in tracked)
            if (p.name == r.prayer) p,
      },
    );
  }

  /// Marks the prayer if it is not marked, otherwise clears the mark.
  Future<void> toggle(String day, Prayer prayer) async {
    if (!tracked.contains(prayer)) return;
    final existing =
        await (_db.select(_db.prayerLog)
              ..where((r) => r.day.equals(day) & r.prayer.equals(prayer.name)))
            .getSingleOrNull();
    if (existing != null && existing.state == 'done') {
      await (_db.delete(
        _db.prayerLog,
      )..where((r) => r.day.equals(day) & r.prayer.equals(prayer.name))).go();
    } else {
      await _db
          .into(_db.prayerLog)
          .insertOnConflictUpdate(
            PrayerLogData(day: day, prayer: prayer.name, state: 'done'),
          );
    }
  }

  /// How many of the five prayers are marked on each day of a month, keyed by
  /// day of month. Days with nothing marked are absent: nothing is "missed".
  Stream<Map<int, int>> watchMonth(int year, int month) {
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    return (_db.select(_db.prayerLog)
          ..where((r) => r.day.like('$prefix%') & r.state.equals('done')))
        .watch()
        .map((rows) {
          final out = <int, int>{};
          for (final r in rows) {
            if (!tracked.any((p) => p.name == r.prayer)) continue;
            final d = int.tryParse(r.day.substring(prefix.length));
            if (d != null) out[d] = (out[d] ?? 0) + 1;
          }
          return out;
        });
  }
}
