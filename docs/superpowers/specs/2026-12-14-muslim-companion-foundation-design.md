# Muslim Companion — Foundation Design (Phase 1; see docs/roadmap/phases.md for all five phases)

Status: approved approach (option 1: documents first, then test-first code). Date: 2026-12-14.

## Intent and why
A trustworthy, offline-first, multilingual Muslim companion (prayer, Quran, Hadith, Sunnah, stories/Seerah, learning, travel, Hajj/Umrah, community). Muslims worldwide will review the finished app, so every claim must be traceable and checkable by them. Accuracy is the foundation; feature count is secondary.

## Standing rules (from the owner)
1. Use only trusted, established, checkable sources. No scraped sites, no AI-generated religious content, no guesses.
2. **Every piece of religious or calculated content records its source** (title, author/compiler, edition, URL/reference, licence, retrieval date, checksum where a file) next to the content itself.
3. Review happens once, when the full app is done. Until then every item carries status `unreviewed`; nothing is marked `verified` by me.
4. If no trusted source is found, leave a documented gap. Never fill it in.
5. Do not claim a source or integration works until it has been tested.
6. **All platforms:** one app for Android, iOS, web, Windows, macOS and Linux. Core logic (prayer engine, content, search, relationships) is pure Dart and shared. Anything platform-specific sits behind an interface with a documented per-platform capability and fallback.

## Goals
- Phase 0 documents (deliverables A–G) in `docs/`, researched with real lookups.
- Phase 1 vertical slice, test-first: prayer engine validated against published reference timetables, DST/time-zone tests, Quran import with checksum and count validation, Arabic/English, offline essentials.

## Non-goals / anti-goals
- No bulk religious content before its source record exists.
- No account requirement, no analytics, no public worship scores.
- No graph database; relationships are plain tables with a provenance column.
- No AI-generated Quran/Hadith/translations/relationships presented as established.

## Constraints
- Platform differences are researched from official docs, not assumed. Known areas to verify per platform: reliable prayer alarms and notification limits (iOS local-notification caps and sound rules, Android exact alarms, web/desktop have no dependable background alerts), widgets (Android widgets, iOS WidgetKit), watch (Wear OS, watchOS), car (Android Auto, CarPlay), compass/sensors (absent on desktop), background audio.
- Where a platform cannot do something, the app says so and offers the supported alternative; it never pretends.
- Existing repo is an untouched Flutter template (`lib/main.dart` counter demo); stack is Flutter/Dart with native Kotlin where needed (alarms, widgets, media session).
- Not a git repository yet.

## Approaches considered
1. **Documents first, then code (chosen).** Clear paper trail for reviewers; decisions settled before code depends on them.
2. Prayer engine first — faster visible progress, risk of rework of data/storage.
3. Quran reader first — same trade-off.

## Decisions made
- Flutter/Dart core, local SQLite with FTS for content and search, pure-Dart prayer engine with no network.
- Content model: every row links to a `source` record; relationships carry type, provenance class and verification status.
- Provenance classes: established / historical source / scholarly interpretation / thematic / suggested-unverified.

## Left to the builder
Exact package choices (checked for licence and maintenance), schema details, UI design system, per-module test layout.
