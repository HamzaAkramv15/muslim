import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/data/app_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('rejects review status verified', () async {
    expect(
      () => db.customStatement(
        "INSERT INTO sources (id,kind,title,licence,url,edition,retrieved,review_status) "
        "VALUES ('s','quran_text','t','l','u','e','2026-12-14','verified')",
      ),
      throwsA(anything),
    );
  });

  test(
    'established relationships exclude suggested and sourceless links',
    () async {
      await db
          .into(db.sources)
          .insert(
            SourcesCompanion.insert(
              id: 'tanzil-quran-uthmani',
              kind: 'quran_text',
              title: 'Tanzil',
              licence: 'CC BY 3.0',
              url: 'https://tanzil.net',
              edition: '1.1',
              retrieved: '2026-12-14',
              reviewStatus: 'unreviewed',
            ),
          );
      Future<void> rel(String id, String cls, String? source) => db
          .into(db.relationships)
          .insert(
            RelationshipsCompanion.insert(
              id: id,
              fromId: 'quran:2:255',
              toId: 'hadith:x',
              type: 'explained_by',
              provenanceClass: cls,
              sourceId: Value(source),
              reviewStatus: 'unreviewed',
            ),
          );
      await rel('a', 'established', 'tanzil-quran-uthmani');
      await rel('b', 'suggested', null);
      await rel('c', 'established', null);
      final ids = (await db.establishedRelationships()).map((e) => e.id);
      expect(ids, ['a']);
    },
  );

  test('unknown provenance class is rejected', () async {
    expect(
      () => db
          .into(db.relationships)
          .insert(
            RelationshipsCompanion.insert(
              id: 'z',
              fromId: 'a',
              toId: 'b',
              type: 't',
              provenanceClass: 'trusted-by-ai',
              reviewStatus: 'unreviewed',
            ),
          ),
      throwsA(anything),
    );
  });

  test('user data tables are separate and start empty', () async {
    expect(await db.select(db.bookmarks).get(), isEmpty);
    expect(await db.select(db.notes).get(), isEmpty);
    expect(await db.select(db.prayerLog).get(), isEmpty);
  });
}
