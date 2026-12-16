import 'package:drift/drift.dart';

import '../../data/app_database.dart';

/// Private fasting marks (Ramadan). Same promise as prayer tracking: on the
/// device only, nothing is ever recorded as missed, no streaks.
class FastTracker {
  FastTracker(this._db);
  final AppDatabase _db;

  Stream<bool> watchDay(String day) => (_db.select(
    _db.fastLog,
  )..where((r) => r.day.equals(day))).watch().map((rows) => rows.isNotEmpty);

  Future<void> toggle(String day) async {
    final del = await (_db.delete(
      _db.fastLog,
    )..where((r) => r.day.equals(day))).go();
    if (del == 0) {
      await _db.into(_db.fastLog).insert(FastLogData(day: day));
    }
  }

  /// Marked days between two day keys, both included.
  Stream<int> watchCount(String from, String to) =>
      (_db.select(_db.fastLog)..where(
            (r) =>
                r.day.isBiggerOrEqualValue(from) &
                r.day.isSmallerOrEqualValue(to),
          ))
          .watch()
          .map((rows) => rows.length);
}
