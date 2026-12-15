# Integration Matrix (draft, `unreviewed`)

Technical dependencies are listed here. Religious evidence relationships are stored separately in the `relationship` table with provenance, never inferred from this matrix.

| Feature | Consumes | Provides | Shared services | Location/time | Offline | Needs religious review |
|---|---|---|---|---|---|---|
| Location | GPS, saved places | coordinates, zone | location service | yes | last known | no |
| Prayer engine | location, date, method | schedule | clock, tz | yes | yes | yes (times) |
| Notifications | schedule, settings | alerts | scheduler | yes | yes | no |
| Qibla | location, sensor | bearing | location | yes | yes | method note |
| Quran | text, translations | verses | content store, bookmarks, audio | no | yes | yes |
| Audio | audio files | playback | audio engine, downloads | no | yes | yes |
| Home | schedule, progress | summary | all above | yes | yes | no |
| Hijri/Ramadan | location, calendar data | dates, fasting times | clock, prayer engine | yes | yes | yes |
| Search | indexes | results | search index | no | yes | yes |
| Hadith/Sunnah/stories | content store | texts, links | relationships, notes | no | yes | yes |

## Shared services (one each)
Location, clock/time zone, notification scheduler, audio engine, bookmarks and notes, search index, download manager, settings, content store with provenance.

## Reports
- **Missing integrations:** none beyond content gaps.
- **Duplicate functionality risk:** several modules want their own scheduler/bookmark store; forbidden.
- **New opportunities:** deferred until the relevant phase plan.
