# Deliverable D: Technical Architecture

Status: draft, `unreviewed`. Source ids from `docs/sources/registry.yaml`.

## Platforms and capability table
One Flutter codebase for Android, iOS, web, Windows, macOS, Linux. Verified so far: flutter_local_notifications 23.1.0 lists all six platforms on pub.dev (`flutter-local-notifications`); `adhan-dart` and `dart-timezone-package` list all six.

| Capability | Android | iOS | Web/Desktop | Source |
|---|---|---|---|---|
| Prayer times | yes | yes | yes (pure Dart) | adhan-dart (unvalidated) |
| Scheduled prayer alerts | exact alarm needs permission; may be denied | only the last 64 scheduled are kept (package README) | not confirmed; treat as unsupported until tested | android-exact-alarms-doc, flutter-local-notifications |
| Qibla compass | sensors | sensors | no compass on most desktops: show bearing from location only | not yet researched |
| Home widgets | native Kotlin | WidgetKit (native Swift) | n/a | not yet researched |
| Watch / car | Wear OS, Android Auto | watchOS, CarPlay | n/a | not yet researched |
Rows marked "not yet researched" are open questions, not claims.

## Stack decisions
| Decision | Choice | Alternatives | Why |
|---|---|---|---|
| UI | Flutter/Dart | native per platform, React Native | One codebase for 6 platforms, already scaffolded |
| Core logic | pure Dart packages, no Flutter imports | in widgets | Testable on the VM, shared everywhere |
| Local DB | SQLite with FTS | document DB, Hive | Relational provenance and many-to-many links; FTS for search. Package choice still to verify and register |
| Relationships | plain tables with provenance columns | graph database | Scale does not need one; simpler offline |
| Time zones | `dart-timezone-package` (BSD-2, tz data 2025c) over IANA data | platform APIs only | Same rules on every platform; must ship data updates |
| Prayer engine | own engine validated against references; `adhan-dart` considered as base | use adhan-dart as-is | Library docs do not state method angles; validation fixtures needed first |
| Notifications | `flutter-local-notifications` behind a `PrayerScheduler` interface | direct platform code | Cross-platform; wrapper lets us swap/ add native code |

## Modules (under `lib/`)
`core/` (result types, clock, logging, source and provenance models), `data/` (db, importers with checksum checks), `features/prayer`, `features/quran`, `features/qibla`, `features/notifications`, `features/home`, `features/settings`, `l10n/`. Dependency direction: features → core/data; core imports nothing from features. Later domains (hadith, sunnah, stories, library, search) arrive as new feature modules.

## Database sketch
`source(id, kind, licence, url, edition, retrieved, review_status)`; `content_item(id, type, source_id, language, version, text, checksum)`; `translation(...)` (see C); `relationship(from_id, to_id, type, provenance_class, source_id, review_status)` where provenance_class ∈ established / historical / interpretation / thematic / suggested; `download(id, content_version, size, checksum, state)`; user tables (bookmark, note, prayer_log, settings) kept separate and local-only.

## Key flows
- **Prayer:** location + date + zone + method → engine → schedule → scheduler → notifications. Any input change recomputes; diagnostics record why times changed.
- **Quran import:** file → checksum → count checks → write in one transaction → mark version active; failure keeps previous version.
- **Offline:** content versions downloaded with checksum verification and resumable downloads; stale data is labelled.

## Notifications
One scheduler for all modules. On iOS the package reports only 64 scheduled are kept, so the scheduler plans a rolling window and re-plans on app open. On Android, exact alarms need `SCHEDULE_EXACT_ALARM` (denied by default for most new apps targeting 13+) or `USE_EXACT_ALARM` (for alarm clock/calendar apps) per Android docs; whether a prayer app qualifies is an open store-policy question. Fallback is inexact alarms (window ≥ 10 min) with a clear in-app message. The five-tick signature: feasibility unverified until tested on devices; it is a custom notification sound, separate from the Azan. Apple's sound rules are unconfirmed (`apple-usernotifications-doc` gap).

## Security and privacy
No account, local-first, location used on demand and stored on device, no analytics by default, encrypted storage for journal/notes (library to be chosen and registered), user export and delete. Network calls only for downloads and optional features, documented per feature.

## AI retrieval
Retrieval from reviewed content only, every claim carries source ids, refuses when nothing retrieved. Cannot write to content tables.

## Testing architecture
Pure-Dart unit tests for engine/importers; fixture-based validation against published timetables (once sourced); golden/RTL widget tests; integration tests for the six journeys; registry validator in CI.
