# Deliverable B: Religious Accuracy and Source Strategy

Status: draft by the builder. Every item is `unreviewed`. Labels used below: **[Source]** established by a named source, **[Convention]** calculation convention, **[Interpretation]** scholarly interpretation, **[Uncertain]** not established. Source ids refer to `docs/sources/registry.yaml`.

## 1. Source registry
One YAML record per source, machine-validated (`tool/validate_registry.dart`). Status is only `unreviewed` or `gap`. A reviewer, not the builder, may later change a record to verified. In the database, every content row stores a `source_id` and every relationship stores its own provenance (see D).

## 2. Quran verification pipeline
- **Text source:** `tanzil-quran-uthmani`, v1.1 (2021-02-12) **[Source]**. Its terms forbid changing the text **[Source]**, so the app stores the file unmodified with Tanzil's copyright notice and shows attribution with a tanzil.net link.
- **Madinah Mushaf page layout and fonts:** `kfgqpc-quran-data` is a **gap**. Its terms pages returned 404, so page-by-page mushaf mode cannot ship until terms are read and the data is found **[Uncertain]**.
- **Import checks, run on every import and in CI:** 114 surahs; surah order; per-surah ayah counts equal to a count table taken from a second independent source (to be chosen and registered, since Tanzil's own file cannot check itself); SHA-256 of the file equals the pinned checksum; no empty ayah; ayah text byte-identical to the pinned file. A failing import produces an error screen and never partial data.
- **Search** uses a separate derived index (stripped diacritics). The displayed text is never the derived form.
- **Audio alignment:** `quran-audio` is a **gap**; verse timings must come from the reciter's provider, never fixed durations.

## 3. Translation management
- `tanzil-translations` is a **gap**: non-commercial only, no per-translation licence, redistribution of the list not allowed **[Source]**. Owner decision needed on commercial status.
- Every translation row stores translator, edition, language, source id, completeness flag, licence. Translations are never merged and never machine-generated.
- Native-language and religious reviewers check verse mapping and wording before a language is marked ready.

## 4. Hadith verification
- No cleared source yet: `sunnah-com`, `fawazahmed0-hadith-api`, `hadeethenc` are all **gaps** (see research notes). The app ships no hadith text until one is cleared.
- Model when cleared: collection, book, chapter, number **with the numbering system named**, Arabic text, translation, narrator, grading **with grader and source**; absent grading is stored as "none in source". Disputed gradings store each opinion with its authority.

## 5. Tafsir
`other-hadith-and-tafsir` is a **gap**. Same rules: authorship, original language, edition, verse mapping, kept separate from Quran text. AI explanations are never labelled as a scholar's work.

## 6. Adhkar and duas
Every entry needs a source id and reference, repetition count only if the source gives one. No source found yet, so no adhkar content is bundled. [Uncertain]

## 7. Prayer calculation verification
- Candidate libraries `adhan-dart` (MIT, v2.0.2) and `adhan-original` (MIT) exist **[Source]**, but neither README states the method angles **[Source]**; `prayer-method-definitions` is a **gap**.
- Plan: obtain official method definitions and official published timetables for many cities and dates, store them as test fixtures with their source, and fail the build if the engine differs by more than an agreed tolerance. The engine is never its own reference.
- DST: use `iana-tzdb` (public domain **[Source]**) via `dart-timezone-package` (BSD-2, tz data 2025c at last check). Recompute from date, coordinates and zone; never add an hour.
- High latitudes: calculations outside supported conditions show an explicit limitation and offered alternatives, never a silent guess.

## 8. Hijri calendar methodology
- Calculated (Umm al-Qura) and sighted dates are different things. The only source read says the calculated calendar often differs from sighting-based communities by one to three days **[Source]**.
- `umm-al-qura-vangent` has no stated licence or range: **gap**. The app shows calculated dates with a "calculated" label, supports manual adjustment, and never presents Ramadan or Eid start as settled.

## 9. Review process
1. Builder records the source and marks `unreviewed`.
2. After the full app is built, the owner's worldwide reviewers check items against the cited sources.
3. A reviewer's decision (name, date, notes) is stored; only then may status change. Builder never edits it.

## 10. Correction and incident response
Report button on every religious item → issue record → severity (wrong Quran text/hadith attribution/prayer-time bug = critical) → affected data versions identified from version history → hotfix of the dataset (content is versioned and downloadable separately from the app) → in-app notice for users who viewed the item → written post-mortem.

## 11. Gaps blocking release
Madinah mushaf data, audio and timings, translations rights, hadith source, tafsir, adhkar sources, prayer method definitions and reference timetables, calendar data, fonts.
