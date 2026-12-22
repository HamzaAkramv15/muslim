import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/notes/notes_repo.dart';

void main() {
  late AppDatabase db;
  late NotesRepo repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = NotesRepo(db);
  });
  tearDown(() => db.close());

  test('a note is kept per verse, newest first, and can be removed', () async {
    await repo.add('quran:2:255', 'first', DateTime(2026, 12, 1));
    await repo.add('quran:2:255', '  second  ', DateTime(2026, 12, 2));
    await repo.add('quran:1:1', 'other', DateTime(2026, 12, 3));
    final all = await repo.watchAll().first;
    expect(all.map((n) => n.body), ['other', 'second', 'first']);
    final forKursi = await repo.watchFor('quran:2:255').first;
    expect(forKursi.map((n) => n.body), ['second', 'first']);
    await repo.remove(forKursi.first.id);
    expect((await repo.watchFor('quran:2:255').first).length, 1);
  });

  test('an empty note is not saved', () async {
    await repo.add('quran:1:1', '   ', DateTime(2026, 12, 1));
    expect(await repo.watchAll().first, isEmpty);
  });
}
