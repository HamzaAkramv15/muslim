import 'package:drift/drift.dart';

import '../../data/app_database.dart';

/// Private adhkar state: starred items and "said today" marks. On the device
/// only. A new day starts empty; nothing is counted as missed, no streaks.
class AdhkarTracker {
  AdhkarTracker(this._db);
  final AppDatabase _db;

  Stream<Set<String>> watchFavourites() => _db
      .select(_db.adhkarFavourites)
      .watch()
      .map((rows) => {for (final r in rows) r.itemId});

  Future<void> toggleFavourite(String id) async {
    final del = await (_db.delete(
      _db.adhkarFavourites,
    )..where((r) => r.itemId.equals(id))).go();
    if (del == 0) {
      await _db.into(_db.adhkarFavourites).insert(AdhkarFavourite(itemId: id));
    }
  }

  Stream<Set<String>> watchDone(String day) =>
      (_db.select(_db.adhkarDone)..where((r) => r.day.equals(day))).watch().map(
        (rows) => {for (final r in rows) r.itemId},
      );

  Future<void> toggleDone(String id, String day) async {
    final del = await (_db.delete(
      _db.adhkarDone,
    )..where((r) => r.itemId.equals(id) & r.day.equals(day))).go();
    if (del == 0) {
      await _db
          .into(_db.adhkarDone)
          .insert(AdhkarDoneData(itemId: id, day: day));
    }
  }
}
