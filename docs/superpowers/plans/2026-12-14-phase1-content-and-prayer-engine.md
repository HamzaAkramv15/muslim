# Phase 1, Milestones 1.2 and 1.3: Content Foundation, Quran Import and Prayer Engine

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (native). Steps use checkbox syntax.

**Goal:** Provenance models, a checksum-verified Tanzil Quran import with count validation, and a pure-Dart prayer-time engine validated against a published timetable and DST invariants.

**Architecture:** Pure Dart under `lib/core/` and `lib/features/`, no Flutter or network imports in engine code. Source data is stored unmodified under `assets/data/` with its notice. The engine takes coordinates, date, method and a UTC offset supplied by the caller (time-zone lookup comes from `timezone` in a later milestone).

**Tech Stack:** Dart/Flutter (existing), `crypto` for SHA-256, `timezone` (BSD-2) for DST tests.

**Spec:** `docs/superpowers/specs/2026-12-14-muslim-companion-foundation-design.md`; sources in `docs/sources/registry.yaml`; method values in registry entry `prayer-method-definitions`; reference values in `diyanet-timetable-reference`.

## Global Constraints
- Never modify the Tanzil text; ship its copyright notice and show "Tanzil Project" with a tanzil.net link (registry `tanzil-quran-uthmani`).
- Nothing is marked `verified`. Method parameters come only from the registry entry; do not use remembered values.
- No network access in engine code. No hard-coded UTC offsets in the engine; offset is an input.
- Tests are pure Dart (`flutter test`).

## Review Focus
- Polar/high-latitude date where Fajr or Isha does not exist → engine returns an explicit "unavailable" result, never a made-up time.
- Day with a DST change → times stay continuous in UTC (differences of a few minutes), not shifted an hour.
- Quran file with one ayah removed or one character changed → import fails with a named error.
- Hanafi vs standard Asr → Hanafi later than standard.
- Southern hemisphere and equator coordinates produce ordered times.

---

### Task 1: Provenance models
**Files:** Create `lib/core/provenance/source_ref.dart`; Test `test/core/provenance_test.dart`
**Interfaces:** Produces `enum ReviewStatus { unreviewed, gap }` (no `verified` value) and `class SourceRef { final String id; final String? note; const SourceRef(this.id, {this.note}); }`.
- [ ] **Step 1: Write failing tests** `ReviewStatus has no verified value` (assert `ReviewStatus.values.map((e)=>e.name)` equals `['unreviewed','gap']`) and `SourceRef requires non-empty id` (assert throws `AssertionError` for `''`).
- [ ] **Step 2: Run** `flutter test test/core/provenance_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** both types in `source_ref.dart`.
- [ ] **Step 4: Run** same. Expected: PASS.

### Task 2: Quran text import with validation
**Files:** Create `assets/data/quran-uthmani.txt` (Tanzil download, unmodified), `assets/data/quran-uthmani.sha256`, `assets/data/quran-data.xml` (Tanzil metadata, unmodified), `lib/features/quran/quran_importer.dart`; Test `test/features/quran/quran_importer_test.dart`; Modify `pubspec.yaml` (assets, `crypto`).
**Interfaces:** Produces `class QuranImportError implements Exception { final String message; }`, `class Ayah { final int surah; final int ayah; final String text; }`, `List<Ayah> importQuran({required String text, required String expectedSha256, required Map<int,int> ayahCountsBySurah})`, and `Map<int,int> ayahCountsFromMetadataXml(String xml)`.
- [ ] **Step 1: Write failing tests**: `imports real file with 114 surahs and 6236 ayat`; `ayah counts equal metadata XML counts for every surah`; `checksum mismatch throws QuranImportError`; `removed ayah throws QuranImportError naming the surah`.
- [ ] **Step 2: Run** `flutter test test/features/quran`. Expected: FAIL.
- [ ] **Step 3: Download** the Tanzil Uthmani file (txt with `surah|ayah|text` lines) and metadata XML from tanzil.net by the site's documented download; record sha256 to the `.sha256` file; keep the file unmodified including the copyright comment lines. If the download cannot be obtained, stop and record the failure in the ledger.
- [ ] **Step 4: Implement** the importer: parse non-comment lines, verify checksum of the raw file first, then per-surah counts against `ayahCountsBySurah`, total 6236 stated as the app's invariant in a constant with registry id comment.
- [ ] **Step 5: Run** the tests. Expected: PASS.

### Task 3: Calculation method table
**Files:** Create `lib/features/prayer/methods.dart`; Test `test/features/prayer/methods_test.dart`
**Interfaces:** Produces `class CalculationMethod { final String id; final double fajrAngle; final double? ishaAngle; final int? ishaMinutesAfterMaghrib; final String sourceId; }`, `const methods` list, `enum AsrMethod { standard, hanafi }`, `enum HighLatitudeRule { middleOfNight, oneSeventh, angleBased }`.
- [ ] **Step 1: Write failing test** asserting MWL (18, 17), Egyptian (19.5, 17.5), Karachi (18, 18), ISNA (15, 15), Makkah (18.5, isha 90 min), every entry has `sourceId == 'prayer-method-definitions'`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** with values from the registry entry only.
- [ ] **Step 4: Run.** Expected: PASS.

### Task 4: Solar position and prayer times
**Files:** Create `lib/features/prayer/prayer_engine.dart`; Test `test/features/prayer/prayer_engine_test.dart`
**Interfaces:** Consumes Task 3 types. Produces `class PrayerTimes { final DateTime? fajr, sunrise, dhuhr, asr, maghrib, isha; }` (UTC) and `PrayerTimes computePrayerTimes({required DateTime date, required double latitude, required double longitude, required CalculationMethod method, AsrMethod asr = AsrMethod.standard, HighLatitudeRule highLatitude = HighLatitudeRule.angleBased})` where `date` is the local calendar date; results are UTC instants.
- [ ] **Step 1: Write failing tests**: `times are ordered fajr<sunrise<dhuhr<asr<maghrib<isha for London 2026-06-21 under MWL`; `hanafi asr is later than standard asr`; `equator and southern hemisphere (Sydney 2026-12-14) are ordered`; `polar summer (Tromso 69.65N, 2026-06-21) returns null isha or fajr and never throws`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** with the standard solar equations (declination, equation of time, hour angle) as in the praytimes algorithm; Asr by shadow factor 1 or 2; Makkah Isha = maghrib + minutes; null when the hour-angle argument is outside [-1,1] and the high-latitude rule yields no time.
- [ ] **Step 4: Run.** Expected: PASS.

### Task 5: Reference and DST validation
**Files:** Create `test/features/prayer/reference_validation_test.dart`
**Interfaces:** Consumes `computePrayerTimes`.
- [ ] **Step 1: Write tests** (they may fail first): `Ankara 2026-12-14 matches Diyanet within 3 minutes` with fixture imsak 06:25, gunes 07:55, ogle 12:48, ikindi 15:10, aksam 17:31, yatsi 18:56 local (UTC+3), lat 39.93, lon 32.86, MWL-like 18/17 angles; same for 2026-12-23 values `06:30, 08:00, 12:52, 15:14, 17:34, 19:00`; `UTC dhuhr moves less than 3 minutes between 2026-03-28 and 2026-03-29 and 2026-10-24/25 in London` (using `timezone` for the DST dates).
- [ ] **Step 2: Run.** If a value is outside tolerance, record the actual difference in the ledger and investigate with systematic-debugging; do not widen tolerance beyond 3 minutes without a ruling.
- [ ] **Step 3: Run suite** `flutter test`. Expected: all pass.
