# Deliverable A: Feature Catalogue

Status: draft, `unreviewed`. `data_status` refers to `docs/sources/registry.yaml`. A feature whose data is a gap is **blocked** and may not ship content.

Fields per feature: purpose; user stories; dependencies; data; offline; localisation; accessibility; privacy; risks; acceptance. Phase 1 features are detailed here; later phases keep one-line entries until their phase plan.

## Phase 1
| Feature | Purpose | Data / data_status | Offline | Key risk | Acceptance |
|---|---|---|---|---|---|
| Location engine | Find coordinates, zone, city; manual/saved places | geodata-and-mosques (gap for city list); iana-tzdb ok | last known + manual | wrong zone | Zone correct across DST test dates |
| Prayer times | Daily/weekly/monthly times, next prayer | prayer-method-definitions (**gap**); adhan-dart candidate | yes | wrong times | Matches published timetables within agreed tolerance |
| Prayer alerts | Notifications, five-tick option | flutter-local-notifications, android-exact-alarms-doc ok; apple doc gap | scheduled locally | OS kills, iOS 64 cap | Reschedules after reboot/DST/location change on device |
| Qibla | Direction and compass | no external data (calculation); sensor limits unresearched | yes | magnetometer error | Bearing matches reference values; accuracy warning shown |
| Quran reader | Read full text, navigate, bookmark | tanzil-quran-uthmani ok (no modification); kfgqpc (**gap**) for mushaf pages | yes | corruption | Import checks pass; attribution shown |
| Quran translations | Show attributed translations | tanzil-translations (**gap**, non-commercial) | download | rights | Only permitted translations ship |
| Recitation audio | Play by verse | quran-audio (**gap**) | download | licence, alignment | Blocked until sourced |
| Home dashboard / settings | Daily overview, preferences | none | yes | clutter | Opens offline; settings persist |
| Arabic/English + RTL | Localisation | arabic-fonts (**gap**) | yes | typography | RTL tests pass |

## Phase 2 to 5 (one line each)
Adhkar/duas (**blocked**, no source), Tasbih, Salah/wudu guides (**blocked**), Sunnah prayers (**blocked**), prayer tracking, widgets, Hijri calendar (umm-al-qura-vangent **gap**), Ramadan, fasting, khatm planner · tafsir (**blocked**), hifz, tajweed, journal, hadith library (**blocked**), 99 Names, glossary, unified search, knowledge graph · stories, Seerah, Sahaba, reader, learning paths, children's mode, zakat, charity, halal assistant · travel, Hajj/Umrah, mosques (geodata gap), assistant, wearables, car.

## Blocked by missing source
Madinah mushaf pages, translations, audio, hadith, tafsir, adhkar, prayer-method definitions and references, calendar data, fonts, city and mosque data, Apple notification doc confirmation.
