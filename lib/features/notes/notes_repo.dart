import 'package:drift/drift.dart';

import '../../data/app_database.dart';

/// The reader's own notes on a verse. Private: stored on the device only and
/// never sent anywhere. The text is the user's, not content from a source.
/// An item id has the form `quran:SURAH:AYAH`.
class NotesRepo {
  NotesRepo(this._db);
  final AppDatabase _db;

  Future<void> add(String itemId, String body, DateTime now) async {
    final text = body.trim();
    if (text.isEmpty) return;
    await _db
        .into(_db.notes)
        .insert(
          NotesCompanion.insert(itemId: itemId, body: text, createdAt: now),
        );
  }

  Future<void> remove(int id) =>
      (_db.delete(_db.notes)..where((n) => n.id.equals(id))).go();

  /// Newest first.
  Stream<List<Note>> watchAll() =>
      (_db.select(_db.notes)..orderBy([
            (n) =>
                OrderingTerm(expression: n.createdAt, mode: OrderingMode.desc),
          ]))
          .watch();

  Stream<List<Note>> watchFor(String itemId) =>
      (_db.select(_db.notes)
            ..where((n) => n.itemId.equals(itemId))
            ..orderBy([
              (n) => OrderingTerm(
                expression: n.createdAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();
}
