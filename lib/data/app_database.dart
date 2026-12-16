import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// One row per registry source (docs/sources/registry.yaml). `review_status`
/// can never be 'verified' here: that is decided outside the app by reviewers.
class Sources extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get licence => text()();
  TextColumn get url => text()();
  TextColumn get edition => text()();
  TextColumn get retrieved => text()();
  TextColumn get reviewStatus => text().customConstraint(
    "NOT NULL CHECK (review_status IN ('unreviewed','gap'))",
  )();
  @override
  Set<Column> get primaryKey => {id};
}

/// Canonical religious or reference content. Never written by AI.
class ContentItems extends Table {
  TextColumn get id => text()(); // e.g. quran:2:255
  TextColumn get type => text()();
  TextColumn get sourceId => text().references(Sources, #id)();
  TextColumn get language => text()();
  TextColumn get version => text()();
  TextColumn get body => text()();
  TextColumn get checksum => text().nullable()();
  @override
  Set<Column> get primaryKey => {id, language};
}

@DataClassName("TranslationRow")
class Translations extends Table {
  TextColumn get id => text()(); // e.g. en.sahih
  TextColumn get language => text()();
  TextColumn get translator => text()();
  TextColumn get edition => text()();
  TextColumn get sourceId => text().references(Sources, #id)();
  BoolColumn get complete => boolean()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Knowledge-graph edge with provenance. Only rows with class 'established'
/// and a source may be shown as evidence.
class Relationships extends Table {
  TextColumn get id => text()();
  TextColumn get fromId => text()();
  TextColumn get toId => text()();
  TextColumn get type => text()();
  TextColumn get provenanceClass => text().customConstraint(
    "NOT NULL CHECK (provenance_class IN "
    "('established','historical','interpretation','thematic','suggested'))",
  )();
  TextColumn get sourceId => text().nullable().references(Sources, #id)();
  TextColumn get reviewStatus => text().customConstraint(
    "NOT NULL CHECK (review_status IN ('unreviewed','gap'))",
  )();
  @override
  Set<Column> get primaryKey => {id};
}

// ---- Personal data: local only, never exported without user action. ----

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get itemId => text()();
  TextColumn get collection => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
}

class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get itemId => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
}

class PrayerLog extends Table {
  TextColumn get day => text()(); // yyyy-mm-dd
  TextColumn get prayer => text()();
  TextColumn get state => text()(); // done / missed / skipped
  @override
  Set<Column> get primaryKey => {day, prayer};
}

/// Private fasting marks: a row exists only for a day the user marked.
class FastLog extends Table {
  TextColumn get day => text()(); // yyyy-mm-dd
  @override
  Set<Column> get primaryKey => {day};
}

@DriftDatabase(
  tables: [
    Sources,
    ContentItems,
    Translations,
    Relationships,
    Bookmarks,
    Notes,
    PrayerLog,
    FastLog,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(fastLog);
    },
  );

  /// Evidence-grade links only: established AND with a source.
  Future<List<Relationship>> establishedRelationships() {
    return (select(relationships)..where(
          (r) =>
              r.provenanceClass.equals('established') & r.sourceId.isNotNull(),
        ))
        .get();
  }
}
