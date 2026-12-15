# Deliverable E: UX Blueprint

Status: draft, `unreviewed`.

## Navigation (five destinations)
Home · Quran · Worship · Explore · Profile. Deeper features live inside these; nothing else on the bottom bar. On wide screens (web/desktop) it becomes a side rail.
- **Home:** greeting, location, Hijri (labelled calculated) and Gregorian date, next prayer and countdown, five prayers, Qibla shortcut, continue Quran. Context changes (Friday, Ramadan, pre-Fajr) are optional and shown as one subtle card, never rearranging the screen.
- **Quran:** reader, surah/juz index, bookmarks, downloads.
- **Worship:** prayer times, Qibla, adhkar, Tasbih, tracking (later phases add guides).
- **Explore:** library, stories, learning, travel (later phases).
- **Profile:** settings, language and content-language, location, calculation method, notifications, privacy, downloads, report-an-error.

## Journeys (from the brief)
A Fajr · B Quran learning · C Islamic history · D Ramadan · E Travel · F Hajj. Each is an end-to-end test in Phase 5; Phase 1 covers the first half of A.

## Screen states
Every screen defines: loading (skeleton, no spinner over the Quran), empty (explains and offers the action), error (says what failed, what was kept, how to retry), stale (shows age of cached data), unavailable-on-this-platform (explains and offers the alternative), content-not-cleared (shown instead of any content that is a registry `gap`).

## Prayer experience
Next prayer, countdown, five-mark motif (optional five-part visual of the day's prayers), method shown on screen, "why did this time change?" diagnostics. Location settings: automatic, locked, manual city, saved places.

## Quran reading
Unmodified text in a reader with Arabic size control, translation under each ayah with translator name, bookmark with instant feedback, last-read resume. Mushaf page mode only when page data is cleared (gap).

## Accessibility
Text scaling to 200%, 48dp touch targets, contrast themes, screen-reader labels in the content language, reduce-motion setting, RTL mirroring.

## Design tokens
Colour, type (Arabic and Latin scales), spacing, radius, elevation defined once in `lib/core/design/` (created in Phase 1.7). Light, dark, high-contrast.

## Notification identity
Optional five-tick sound plus matching vibration pattern, off by default only if the user picks the Azan; selectable among: five-tick, Azan, Azan + separate indicator, standard, silent, custom. Feasibility unverified (see D).
