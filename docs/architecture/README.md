# Architecture index (Phase 1, milestone 1.1)

All content is `unreviewed`; the owner's reviewers check everything at the end.

| Deliverable | File |
|---|---|
| A Feature catalogue | A-feature-catalogue.md, integration-matrix.md |
| B Religious accuracy and sources | B-religious-accuracy.md |
| C Multilingual | C-multilingual.md |
| D Technical architecture | D-technical-architecture.md |
| E UX blueprint | E-ux-blueprint.md |
| F Roadmap | F-roadmap.md, ../roadmap/phases.md |
| G Risk register | G-risk-register.md |
| Sources | ../sources/registry.yaml, research-notes.md |

## Gaps (no cleared source; nothing from these ships)
Madinah mushaf data (KFGQPC terms unreadable), Quran audio and timings, translations (Tanzil non-commercial), hadith (sunnah.com 403, community dataset has no data licence, HadeethEnc unreachable), tafsir and other collections, adhkar sources, prayer-method definitions and reference timetables, Umm al-Qura data, fonts, city and mosque data, Apple notification doc confirmation.

## Assumptions needing review
Title strings "Muslim" / "مسلم" are placeholders. Platform capability rows marked "not yet researched" in D. Package versions are as seen on pub.dev on 2026-12-14. The `adhan_dart` library has not been validated.

## Owner decisions needed
Commercial or non-commercial release; which Madinah mushaf and hadith/tafsir sources to pursue; audio reciters; app name.

## Update 2026-12-14 (owner answers)
- Non-commercial and non-profit: confirmed. Tanzil translations become usable subject to each translator's terms.
- App name for now: "Muslim".
- Round 2 research in `docs/sources/research-notes.md`. Still no cleared Madinah mushaf layout, hadith source, tafsir licences, or Yasser Al-Dosari / Muhammad Refaat audio rights. Next owner actions: permission requests and a Quran Foundation developer account.
