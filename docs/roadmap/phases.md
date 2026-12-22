# Roadmap: Five Phases

Rules that apply to every phase (from the owner):
- **All platforms:** Android, iOS, web, Windows, macOS, Linux from one Flutter codebase. Every feature ships with a per-platform capability note and fallback; each phase's acceptance is tested on at least Android and iOS, with web and desktop checked for what they support.
- Only trusted, checkable sources. Every content item records its source next to it.
- Nothing is marked `verified` by the builder. Items stay `unreviewed` until the owner's worldwide reviewers check the finished app.
- No trusted source found means a documented `gap`, never a guess.
- A phase is done only with evidence: passing tests, a populated source registry and written limitations.

Early decisions that must be settled in Phase 1 to avoid rewrites: content and source schema, relationship (knowledge-graph) tables with provenance, localisation and content-language model, one shared notification scheduler, one shared audio engine, one shared bookmark/notes store, one download manager, location and time-zone service.

---

## Phase 1: Foundation and Core Companion

**Goal:** a trustworthy base plus production-quality prayer and Quran essentials, offline, in Arabic and English.

**Milestones**
- 1.1 Research and architecture: source registry and validator, deliverables A to G, risk register, design system, project skeleton. (This is the existing plan, `docs/superpowers/plans/2026-12-14-phase0-research-and-architecture.md`.)
- 1.2 Content and relationship foundation: source, content-item and relationship tables, versioning, checksum import pipeline, provenance classes.
- 1.3 Location, time zones and prayer engine: pure-Dart calculation, multiple methods, Asr settings, high-latitude rules, DST via IANA data, offline last-known location, diagnostics for changed times.
- 1.4 Notifications: shared scheduler, per-prayer settings, reboot, time-zone and DST recovery, optional five-tick signature kept separate from the Azan, documented OS limits on Android and iOS (and what web/desktop can and cannot do).
- 1.5 Qibla: calculation, compass with calibration warnings, map, offline.
- 1.6 Quran: verified Uthmani text, Mushaf pages, juz/hizb navigation, attributed translations, reciter audio with verse alignment, bookmarks, last-read position, downloads.
- 1.7 Home dashboard, settings, Arabic and English with RTL, accessibility basics, privacy and no-account design.

**Tests and evidence:** prayer times checked against published official timetables for many cities and dates, DST transition tests, 114 surahs and per-surah ayah counts, checksum failure shows an error and never partial data, notification reschedule tests, RTL widget tests.

**Risks:** wrong prayer times, notification kill by the OS, corrupted Quran data, unclear audio or translation licences.

**Acceptance:** an offline device shows correct times, Qibla and the full Quran with attributed translations; every source is in the registry.

---

## Phase 2: Daily Worship, Sunnah Practice and Calendar

**Status (2026-12-22): built, awaiting review.** 2.1 adhkar and duas (hadith-backed, stars, per-day marks, Quran adhkar); 2.2 wudu, Duha, night prayer, Witr, Istikhara and the prayer guides (scholarly differences stated as a gap, see research-notes Round 7); 2.3 prayer tracking and the Android widget (iOS WidgetKit deferred to 5.5 by owner decision, Wear OS/watchOS belong to Phase 5); 2.4 Hijri calendar with every common event, each labelled by how it is backed, Ramadan card, fasting days (including the white days and the fast of Dawud), khatm planner; 2.5 dhikr of the day and a Friday card, labelled unreviewed because no entry has been reviewed yet. Open gaps: Duha/Witr scholarly differences; dates of New Year, Mawlid and mid-Sha'ban.

**Goal:** everything a Muslim uses daily around the five prayers, with the Sunnah woven in.

**Milestones**
- 2.1 Adhkar and duas with sources, counts only where the source gives them, favourites, completion, Tasbih counter.
- 2.2 Salah and wudu guides, Sunnah prayers (rawatib, witr, duha, tahajjud, istikhara, and others) with status and scholarly differences, shown around the matching prayer, all reminders optional.
- 2.3 Prayer tracking (private, no streak pressure), widgets for next prayer and timetable.
- 2.4 Hijri calendar (calculated versus sighted, clearly labelled), events, Ramadan mode (suhoor and iftar from local times), voluntary fasting, Quran khatm planner.
- 2.5 Daily Sunnah of the day from reviewed entries only, Friday and Ramadan context options.

**Tests and evidence:** every adhkar entry has a source id, hijri conversions checked against a published reference, planner date maths tests.

**Risks:** unsourced adhkar counts, disputed fasting days presented as agreed.

**Acceptance:** a user can follow a full day of worship offline; no entry lacks a source.

---

## Phase 3: Quran Depth, Hadith and Knowledge Library

**Goal:** understanding, memorising and researching, with search across it all.

**Status (2026-12-22): partly built, awaiting review.** Built: verse notes and the memorisation plan with revision (3.2), translation comparison (3.2, already in the study sheet), adhkar in search (3.5), sourced verse-to-hadith links with provenance (3.6), bookmarks and notes together in the Library (3.7). Tafsir (3.1) exists but its per-edition rights are unread (still a gap). Recorded gaps, not built: 99 Names, glossary, tajweed (3.4, 3.2), hadith narrators and cross-references (3.3), transliteration search, a unified audio queue. See research-notes Round 8.

**Milestones**
- 3.1 Tafsir (only works whose rights are cleared), verse-linked, kept separate from Quran text.
- 3.2 Hifz planner, revision schedules, tajweed colouring and lessons, translation comparison, Quran journal and notes.
- 3.3 Hadith library: collections with original numbering, grading with named authority, narrators, cross-references.
- 3.4 99 Names, glossary, Islamic library entries.
- 3.5 Unified multilingual search (diacritic-insensitive Arabic, transliteration, references, topics) over indexed translations only.
- 3.6 Knowledge graph links between verse, hadith, sunnah and tafsir, each with provenance class and status; suggested links stay hidden until reviewed.
- 3.7 Shared bookmarks, notes and audio queue across all of these.

**Tests and evidence:** hadith attribution and numbering tests per collection, search test sets in Arabic and English, no link without provenance.

**Risks:** hadith licences and gradings, translation rights, search returning mismatched language.

**Acceptance:** a verse opens to its sourced tafsir and related hadith; every grading names its authority.

---

## Phase 4: Stories, Seerah, Learning and Lifestyle

**Goal:** the storytelling and learning department, plus practical lifestyle tools.

**Milestones**
- 4.1 Editorial governance for stories: source classification, chapter model, reviewer trail.
- 4.2 Prophet stories, Seerah, Sahaba and scholars, beginning with the entries whose sources are cleared; maps, family trees and timelines only with cited sources.
- 4.3 Story reader (short and full modes, audio narration, offline, progress), non-figurative artwork only.
- 4.4 Learning paths: new-Muslim path, quizzes, flashcards, children's mode with parental controls.
- 4.5 Zakat calculator with stated methodology, charity records, halal product assistant that never declares uncertain products halal.
- 4.6 Additional languages added one at a time after native review.

**Tests and evidence:** each story has per-event source classes, quiz items trace to text, zakat tests against worked examples from a published source.

**Risks:** invented detail, weak narrations, translation quality, child privacy.

**Acceptance:** each published story has complete source records; unsupported details appear as stated gaps.

---

## Phase 5: Travel, Pilgrimage, Community and Advanced Ecosystem

**Goal:** wherever the user is, plus the optional advanced layer.

**Milestones**
- 5.1 Travel mode: location-change handling, home schedule kept, journey prayer planning, qasr and combining information with scholarly differences, no auto-ruling from GPS.
- 5.2 Hajj and Umrah companion: sourced guides, counters, duas, checklists, offline pilgrimage mode, tied to the story of Ibrahim.
- 5.3 Mosque finder and My Mosque: verified labels, moderation, iqama separate from calculated times, no invented data.
- 5.4 Islamic assistant: retrieval over the curated, referenced content only, always cites sources, refuses to rule, never writes canonical content.
- 5.5 Advanced widgets (Android widgets, iOS WidgetKit), watch apps (Wear OS, watchOS), car integration (Android Auto, CarPlay) for low-distraction features, family features.
- 5.6 Cross-feature journey tests (Fajr, Quran, history, Ramadan, travel, Hajj), performance and battery audit, remaining languages.

**Tests and evidence:** end-to-end journeys with realistic failures, assistant tests that fail on any uncited claim.

**Risks:** AI hallucination, community data quality, platform restrictions on widgets and Auto.

**Acceptance:** all six journeys pass; the assistant refuses rather than guesses.

---

## After Phase 5

Full-app review by the owner's worldwide reviewers. Each reviewer-approved item can then change from `unreviewed` to `verified`. Corrections follow the incident procedure in the accuracy document.


## Status 2026-12-22 (late)

- Phase 2/3 closed: Jumu'ah mode (Dhuhr shown as Jumu'ah on Fridays, a Jumu'ah screen with Quran 62:9-10 and sourced hadith), Names of Allah as Ibn Majah 3861 whole with count and gradings.
- Phase 4.5: Zakat calculator built (any items, any currency code, nothing converted). Gaps recorded: rates, nisab in grams, rulings (research-notes Round 14).
- Phase 4 not started: stories (need sources), quizzes, children's mode, halal assistant, extra languages.
- Phase 4.1-4.3 started: governance in `docs/governance/stories.md`; Prophets screen (Bukhari book 60); Stories screen with 29 chapters of Ibn Kathir (owner-accepted rights risk), with read marks kept on the device. Not yet: Sahaba, maps, trees, timelines, audio narration, offline story packs.
- Stories redesign + Arabic editions of all four story books done 2026-12-22 (docs/sources/research-notes.md Round 19).
- Phase 4 (later 2026-12-22): Companions screen (36 people, virtues and incidents from Bukhari, Muslim, Tirmidhi), Stories of the Companions (60 chapters, Men Around the Messenger), Quran verses and matched hadith placed inside both story books. Gaps: Abu Bakr/Umar/Uthman/Ali stories, women Companions' stories, maps, trees, timelines, audio.
- Phase 4 (2026-12-22, evening): Stories of the Caliphs (Abu Bakr, Umar, Uthman, Ali, plus Umar ibn Abdul-Aziz; OCR text) and Women Around the Messenger (34 chapters, 53 verses placed); Companions list grew to 44 with eight of the Prophet's wives and Umm Sulaym; Stories and Zakat screens restyled to the new mockup sheets (art in `assets/images/art/`, no prophet-figure art). Gaps: audio, maps/trees/timelines, Arabic edition, verses in the caliphs book (cited by name only), hadith pages for Asma bint Abi Bakr, Ruqayyah, Umm Kulthum, Zaynab bint Muhammad (research-notes Round 18).
