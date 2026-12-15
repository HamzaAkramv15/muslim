# Phase 0: Research, Source Registry and Architecture Implementation Pla

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce the researched source registry, deliverables A–G as documents, and a tested project skeleton, so Phase 1 can be planned on settled decisions.

**Architecture:** Documents live in `docs/`. The source registry is a machine-checked YAML file (`docs/sources/registry.yaml`) validated by a Dart test, so no source record can lack required fields. The Flutter project is reorganised into domain modules under `lib/` with a pure-Dart core that has no Flutter or network imports.

**Tech Stack:** Flutter/Dart (existing, `sdk: ^3.14.0`), `yaml` package for the registry validator, Markdown docs. Web research for sources and licences.

**Spec:** `docs/superpowers/specs/2026-12-14-muslim-companion-foundation-design.md` (original brief supplied by the owner in conversation).

## Global Constraints

- Only trusted, established, checkable sources. No scraped sites, no AI-generated religious content, no guessing.
- Every source record carries: id, title, author/compiler, edition, url, licence, retrieved date, what it provides, limitations, offline support, update policy, fallback, and `review_status: unreviewed`.
- Nothing is ever marked `verified` by the implementer. Only `unreviewed` or `gap` are allowed values until the owner's reviewers act.
- If no trusted source is found for a need, record it as `status: gap`. Do not fill it in.
- A claim about a dataset, licence or API is written only after the implementer opened the source in this task and cites its URL and retrieval date.
- No git repository exists; "commit" steps are replaced by saving files. The owner may run `git init` later.
- Flutter SDK constraint stays `^3.14.0`. No dependency is added without recording its licence and maintenance state in the registry.

## Review Focus

- Registry record missing a licence field → validator test must fail, not pass silently.
- Registry record with `review_status: verified` → validator test must fail.
- A source whose licence forbids redistribution but is marked as bundled offline → validator must fail.
- A `gap` entry referenced by a feature in the catalogue as available → catalogue check must flag it.
- Research page unreachable or licence unclear → record `licence: unknown` and `status: gap`, never assume.

---

### Task 1: Source registry schema and validator

**Files:**
- Create: `docs/sources/registry.yaml`, `docs/sources/README.md`, `tool/validate_registry.dart`
- Modify: `pubspec.yaml` (add dev dependency `yaml`)
- Test: `test/tool/registry_validator_test.dart`

**Interfaces:**
- Produces: `List<String> validateRegistry(String yamlText)` in `tool/validate_registry.dart`, returning a list of error messages (empty means valid).

- [ ] **Step 1: Write failing tests** in `test/tool/registry_validator_test.dart`: `rejects record missing licence`, `rejects review_status verified`, `rejects redistribution_allowed false with bundle_offline true`, `accepts gap record with licence unknown`, `accepts complete unreviewed record`. Each passes inline YAML and asserts the error list is empty or contains the field name.
- [ ] **Step 2: Run** `flutter test test/tool/registry_validator_test.dart`. Expected: FAIL (function not defined).
- [ ] **Step 3: Implement** `validateRegistry` in `tool/validate_registry.dart`. Required fields are listed in Global Constraints. Allowed `review_status`: `unreviewed`, `gap`. Also add `void main()` that reads `docs/sources/registry.yaml`, prints each error, and exits non-zero if any. Allowed `kind`: quran_text, translation, audio, hadith, tafsir, prayer_algorithm, timezone, calendar, geodata, library, other.
- [ ] **Step 4: Run** the same command. Expected: PASS.
- [ ] **Step 5: Write `docs/sources/README.md`** explaining the fields and the rule that reviewers change `review_status` only after their own check. Seed `registry.yaml` with `sources: []`.

### Task 2: Research and record the sources

**Files:**
- Modify: `docs/sources/registry.yaml`
- Create: `docs/sources/research-notes.md`
- Test: `test/tool/registry_validator_test.dart` (add `real registry file validates`)

**Interfaces:**
- Consumes: `validateRegistry` from Task 1.

- [ ] **Step 1: Add the failing test** `real registry file validates` that reads `docs/sources/registry.yaml` and asserts `validateRegistry` returns empty.
- [ ] **Step 2: Research each need by opening the primary source** and recording a registry entry for each: Quran Uthmani text (Tanzil, King Fahd Complex / Quran.com data), Quran translations (Tanzil translation list, per-translator licence), Quran audio (reciter licence and verse-timing data), Hadith (each of the six books plus Muwatta and Musnad Ahmad: available datasets, numbering system, grading source, licence), tafsir (Ibn Kathir, al-Sa'di, al-Tabari, al-Qurtubi: datasets and rights), prayer algorithms and reference timetables (method definitions and official published timetables for validation), IANA tz database, Hijri calendar (Umm al-Qura), geocoding and offline city data, mosque data. For each, write what was opened, the URL and the date into `research-notes.md`.
- [ ] **Step 3: Write registry entries.** Unclear or restrictive licence → `licence: unknown`, `status: gap`, with the reason in `limitations`.
- [ ] **Step 4: Run** `flutter test test/tool/registry_validator_test.dart`. Expected: PASS.

### Task 3: Deliverable B, religious accuracy and source strategy

**Files:**
- Create: `docs/architecture/B-religious-accuracy.md`

- [ ] **Step 1: Write the document** covering: source registry design (point to Task 1), Quran verification pipeline (surah count 114, total ayah count, per-surah ayah counts, checksum of the imported file, page/juz mapping tests), translation management, Hadith verification (edition numbering differences, gradings only with named authority), tafsir strategy, adhkar validation, prayer verification against published timetables, Hijri methodology (calculated vs sighted), review process, correction and incident-response procedure. Mark each statement as established-by-source, scholarly interpretation, calculation convention or uncertain, citing registry ids.
- [ ] **Step 2: Check** that every registry id cited exists in `registry.yaml` (grep each id).

### Task 4: Deliverable C, multilingual architecture

**Files:**
- Create: `docs/architecture/C-multilingual.md`

- [ ] **Step 1: Write the document**: language rollout strategy (Arabic and English first), `flutter_localizations`/ARB approach, RTL, Arabic typography and font licences (record each font in the registry), independent content-language preferences (interface, translation, tafsir, hadith, adhkar, transliteration), translation provenance model, native QA process, cross-language search design (diacritic-insensitive Arabic, transliteration variants, indexed translations only, no machine translation).
- [ ] **Step 2: Verify** the font and ICU/intl claims against the package or font pages and record them in the registry.

### Task 5: Deliverable D, technical architecture

**Files:**
- Create: `docs/architecture/D-technical-architecture.md`

- [ ] **Step 1: Write the document**: module boundaries (the 30 domains grouped into core packages), SQLite schema for sources, content items, relationships (type, provenance class, verification status), data-flow and offline diagrams, location, prayer calculation, notification, media, search, AI-retrieval and security models, testing architecture. Each decision lists alternatives considered and why rejected. Verify every package named (maintenance, licence, platform support) and add it to the registry.
- [ ] **Step 2: Research Android constraints** (exact alarms, notification channel sounds, boot receiver, battery optimisation) from official Android documentation and record the URLs. State the five-tick signature feasibility from those findings, noting that exact behaviour is unverified until tested on a device.

### Task 6: Deliverables E and A, UX blueprint and feature catalogue

**Files:**
- Create: `docs/architecture/E-ux-blueprint.md`, `docs/architecture/A-feature-catalogue.md`, `docs/architecture/integration-matrix.md`

- [ ] **Step 1: Write E**: five-destination navigation, information architecture, journeys A–F from the brief, dashboard structure, empty/loading/error states, accessibility flows, design tokens.
- [ ] **Step 2: Write A and the integration matrix**: per feature the purpose, stories, dependencies, data, offline behaviour, localisation, accessibility, privacy, risks, acceptance criteria, and a `data_status` column pointing at registry ids.
- [ ] **Step 3: Check** that every feature marked available in A has registry sources that are not `gap`; list the rest under "Blocked by missing source".

### Task 7: Deliverables F and G, roadmap and risk register

**Files:**
- Create: `docs/architecture/F-roadmap.md`, `docs/architecture/G-risk-register.md`

- [ ] **Step 1: Write F**: phases 1–7 broken into milestones, each with features, dependencies, tasks, tests, risks, deliverables, acceptance criteria; a section listing early irreversible decisions.
- [ ] **Step 2: Write G**: the risks named in the brief, each with severity and mitigation.

### Task 8: Project skeleton

**Files:**
- Modify: `lib/main.dart`, `pubspec.yaml`, `analysis_options.yaml`, `test/widget_test.dart`, `README.md`
- Create: `lib/core/`, `lib/features/` (placeholder `README.md` per module only), `l10n.yaml`, `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`

**Interfaces:**
- Produces: a `MuslimApp` widget in `lib/app.dart` that sets `localizationsDelegates` and `supportedLocales` (`en`, `ar`) and shows the localised app title.

- [ ] **Step 1: Write failing widget tests** in `test/widget_test.dart`: `shows English title for en locale`, `uses RTL direction for ar locale` (assert `Directionality.of(context) == TextDirection.rtl`).
- [ ] **Step 2: Run** `flutter test`. Expected: FAIL.
- [ ] **Step 3: Implement** `MuslimApp` with generated localisations; remove the counter demo; update README to describe the project and link `docs/`. Arabic title string is a placeholder marked `unreviewed` in a comment in the ARB metadata.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: all pass, no analyzer issues.

### Task 9: Phase 0 hand-off

- [ ] **Step 1:** Write `docs/architecture/README.md` as the index of all deliverables, with a list of every gap and every assumption that needs a reviewer.
- [ ] **Step 2:** Run `flutter test` and `dart run tool/validate_registry.dart`. Expected: pass.
- [ ] **Step 3:** Present the index to the owner, then write the Phase 1 plan from the settled documents.
