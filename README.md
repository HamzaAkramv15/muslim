# Muslim

A private, offline-first Muslim companion for Android, iOS, web, Windows, macOS and Linux, built with Flutter from one codebase. No account, no ads, no tracking. English and Arabic (full right-to-left layout), light and dark.

**Status:** under active development (Phase 2 of 5, see [`docs/roadmap/phases.md`](docs/roadmap/phases.md)). Non-commercial and non-profit. The release build is currently tested on Android; the other platforms build from the same code but are not yet device-tested. **All religious content is marked `unreviewed`.** It will be checked by a team of Muslim reviewers once the app is complete. Until then, do not rely on it as a religious reference.

<p align="center">
  <img src="docs/screenshots/mockup-design/02-home.png" width="230" alt="Home: next prayer and times">
  <img src="docs/screenshots/mockup-design/03-home-arabic-rtl.png" width="230" alt="Home in Arabic, right to left">
  <img src="docs/screenshots/mockup-design/04-home-dark.png" width="230" alt="Home in dark mode">
</p>

## How the app is organised

Five tabs, each with one job:

| Tab | What lives there |
|---|---|
| **Home** | Today: next prayer, verse of the day, continue reading, dhikr of the day, four shortcuts |
| **Quran** | Surahs and juz, Full Quran, the khatma plan, search. Everything scrolls together |
| **Prayer** | Prayer times, tracking, history, Qibla, alert/method/location settings |
| **Worship** | Adhkar and duas, tasbih, wudu and voluntary prayers, Hijri calendar and events, fasting days, khatma |
| **Library** | Bookmarks, where you stopped, hadith, stories, what is waiting for review |

## What it does

### Prayer
- **Prayer times** calculated on the device (no network needed) with the common methods, Asr settings and high-latitude rules. Offline city list, last-known location kept.
- **Alerts** per prayer with exact-time scheduling, two Azan recordings and a quiet five-vibration option. Rescheduled after reboot, time-zone and DST changes.
- **Qibla** compass with calibration warnings, using the World Magnetic Model for declination.
- **Android home-screen widget:** next prayer and today's five times, in the app's colours (light and dark), drawn natively from data the app saves, so it works offline. (iOS WidgetKit is not built yet.)
- **Prayer tracking** with a month history view. Private, on the device, no streaks or pressure.
- **Adhkar and duas** by time of day (morning and evening, sleep, home and travel, mosque, wudu, food, rain, Friday), each one a hadith with its gradings, a private star and a "said today" mark, and a count only where the hadith gives one. Ayat al-Kursi and the end of Surat al-Baqarah come from the unchanged Quran text.
- **Wudu and voluntary prayers:** Duha, the night prayer, Witr and Istikhara, hadith only. Scholarly differences are stated as not yet sourced.
- **Dhikr of the day** on Home (and a Friday card on Fridays), marked as not yet reviewed.
- **Prayer guides** for each prayer, with the Sunnah prayers shown around the matching obligatory prayer.
- **Hijri calendar** (Umm al-Qura, clearly labelled as calculated) with the Gregorian date under each day and the Islamic events: Ashura, Ramadan and Laylat al-Qadr, the two Eids, the days of Hajj (Tarwiyah, Arafah, Nahr, Tashriq), the white days, the sacred months and more. Each event says how it is backed (a hadith, named in a hadith with the date by calendar, or observed by many with no source checked yet), plus seasonal context for Ramadan, Eid and Hajj.

### Ramadan and fasting
- **Ramadan card** with suhoor and iftar times from your chosen method, and a private "I fasted this day" mark.
- **Fasting days** screen with each voluntary fast and the hadith behind it, taken from a pinned dataset with a checksum. Where no trusted source was found, the app says so and shows no date (for example the white days and Eid dates).

### Quran
- Full Uthmani text, 114 surahs, juz navigation, a continuous "Full Quran" reading mode and a stop marker for where you stopped.
- Ten attributed translations (English, Turkish, French, German, Spanish, Russian, Indonesian, Bengali and Urdu), with study sheets per verse.
- Verse audio from a searchable list of reciters. Play to the end of the surah or the juz.
- **Khatm planner:** finish the Quran in a number of days, or by a daily reading time, with sittings placed at prayer times or times you choose.

### Hadith and learning
- Hadith library (Nawawi's Forty, Qudsi, Dehlawi) with Arabic text, translation and topic browsing.
- Tasbih counter, global search across the content, story and learn sections that stay empty until their sources are reviewed.

### Design
Cream paper, forest green and gold, with illustrated scene headers, following the owner's mockup. Scene images are AI-generated mood art and are never presented as depictions of real places or events. No Prophet, Companion or angel is depicted.

<p align="center">
  <img src="docs/screenshots/mockup-design/56-ramadan-card.png" width="190" alt="Ramadan card">
  <img src="docs/screenshots/mockup-design/58-fasting-days.png" width="190" alt="Fasting days">
  <img src="docs/screenshots/mockup-design/55-prayer-history.png" width="190" alt="Prayer history">
  <img src="docs/screenshots/mockup-design/60-khatm-by-time.png" width="190" alt="Khatm plan by daily time">
</p>
<p align="center">
  <img src="docs/screenshots/mockup-design/57-ramadan-card-ar-dark.png" width="190" alt="Ramadan card, Arabic dark">
  <img src="docs/screenshots/mockup-design/50-prayer-guide-isha-ar-dark.png" width="190" alt="Prayer guide, Arabic dark">
  <img src="docs/screenshots/mockup-design/51-full-quran-continuous.png" width="190" alt="Full Quran reading">
  <img src="docs/screenshots/mockup-design/15-qibla-london.png" width="190" alt="Qibla compass">
</p>
<p align="center">
  <img src="docs/screenshots/mockup-design/12-worship.png" width="190" alt="Worship tab">
  <img src="docs/screenshots/mockup-design/05-quran-surahs.png" width="190" alt="Quran tab">
  <img src="docs/screenshots/mockup-design/75-home-shortcuts.png" width="190" alt="Home">
  <img src="docs/screenshots/mockup-design/73-calendar-events-tab.png" width="190" alt="Calendar, events tab">
</p>
<p align="center">
  <img src="docs/screenshots/mockup-design/62-hijri-calendar.png" width="190" alt="Hijri calendar">
  <img src="docs/screenshots/mockup-design/63-hijri-calendar-ramadan-ar-dark.png" width="190" alt="Hijri calendar in Ramadan, Arabic dark">
  <img src="docs/screenshots/mockup-design/70-calendar-arafah-en.png" width="190" alt="Hijri calendar: Hajj days and Eid al-Adha">
  <img src="docs/screenshots/mockup-design/72-calendar-qadr-en-dark.png" width="190" alt="Hijri calendar: last ten nights of Ramadan, dark">
  <img src="docs/screenshots/mockup-design/71-calendar-ashura-ar-dark.png" width="190" alt="Ashura with its hadith, Arabic dark">
</p>
<p align="center">
  <img src="docs/screenshots/mockup-design/64-adhkar.png" width="190" alt="Adhkar and duas">
  <img src="docs/screenshots/mockup-design/66-adhkar-morning.png" width="190" alt="Morning and evening adhkar">
  <img src="docs/screenshots/mockup-design/65-adhkar-sleep-ar-dark.png" width="190" alt="Sleep adhkar with Ayat al-Kursi, Arabic dark">
  <img src="docs/screenshots/mockup-design/67-home-dhikr-friday.png" width="190" alt="Home: dhikr of the day and Friday card, dark">
</p>
<p align="center">
  <img src="docs/screenshots/mockup-design/68-worship-guides.png" width="190" alt="Wudu and voluntary prayers">
  <img src="docs/screenshots/mockup-design/69-worship-guides-ar-dark.png" width="190" alt="Wudu and voluntary prayers, Arabic dark">
</p>
<p align="center">
  <img src="docs/screenshots/mockup-design/10-prayer.png" width="190" alt="Prayer times">
  <img src="docs/screenshots/mockup-design/36-hadith-detail-nawawi.png" width="190" alt="Hadith detail">
  <img src="docs/screenshots/mockup-design/23-tasbih.png" width="190" alt="Tasbih">
  <img src="docs/screenshots/mockup-design/37-hadith-detail-arabic-dark.png" width="190" alt="Hadith, Arabic dark">
</p>

More screens are in [`docs/screenshots/mockup-design/`](docs/screenshots/mockup-design/). They are generated by `test/screenshots/mockup_test.dart`.

## Principles

1. **Sourced or absent.** Every content item records its source in [`docs/sources/registry.yaml`](docs/sources/registry.yaml). If no trusted source could be opened and read, the registry records a `gap` and the app shows nothing rather than a guess.
2. **Never self-verified.** The builder marks content `unreviewed` or `gap`, never `verified`.
3. **Private by design.** Prayer logs, fasting marks and location stay on the device. No account.
4. **Offline first.** Times, Qibla, the Quran and the hadith library work without a connection.

## Build and run

Requires Flutter (stable, Dart 3).

```sh
flutter pub get
flutter run                    # pick a device
flutter run --release -d <id>  # install a release build on a phone
flutter test                   # unit, widget and screenshot tests
dart run tool/validate_registry.dart
```

Localisation files are in `lib/l10n` (`app_en.arb` is the template). Data is generated and checksum-pinned by the scripts in `tool/`.

## Project layout

| Path | Contents |
|---|---|
| `lib/features/` | pure logic: prayer, calendar, Quran, hadith, khatm, notifications, Qibla, search |
| `lib/ui/` | screens and widgets |
| `lib/data/` | Drift (SQLite) database |
| `assets/data/` | Quran text, translations, hadith, prayer guides, fasting days, cities, each with a `.sha256` |
| `docs/architecture/` | feature catalogue, accuracy rules, technical design, risk register |
| `docs/roadmap/phases.md` | the five phases |
| `docs/sources/` | source registry and research notes |
| `docs/release/` | store notes, such as the Play exact-alarm declaration |

## Licence and data

The app code is open source, released under the [MIT License](LICENSE). Contributions are welcome.

The MIT licence covers the code only. The bundled Quran text, translations, hadith data, audio and images keep their own terms and are not relicensed by this repository: several are non-commercial, verbatim-only or restricted from redistribution. Every dataset, its source and its terms are listed in [`docs/sources/registry.yaml`](docs/sources/registry.yaml). Read the entry before reusing any data file. Quran text: Tanzil Project (tanzil.net), CC BY 3.0, verbatim copies only.
