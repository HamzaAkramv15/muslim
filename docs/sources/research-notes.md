# Research notes (retrieved 2026-12-14)

Pages actually opened (via fetch) and what they gave. Anything not listed here was not verified.

| Page | Result |
|---|---|
| https://tanzil.net/docs/text_license | Opened. Verbatim terms recorded in `tanzil-quran-uthmani`. No version/date on page. |
| https://tanzil.net/docs/news | Opened. Text v1.1 released 2021-02-12. |
| https://tanzil.net/docs/tanzil_project | Opened. No terms. |
| https://tanzil.net/trans/ | Opened. Translations non-commercial only; no per-translation licence. |
| https://qurancomplex.gov.sa/en/ and ?p=138 | 404. Terms NOT read. fonts.qurancomplex.gov.sa redirected to site root, not followed. |
| https://sunnah.com/about | 403. Terms NOT read. |
| https://github.com/sunnah-com/api | Opened. No licence or data-use terms found. |
| https://github.com/fawazahmed0/hadith-api (+ LICENSE) | Opened. Unlicense on repo; says nothing on text rights. |
| https://hadeethenc.com | Fetch failed. |
| https://ftp.iana.org/tz/data/LICENSE | Opened. Public domain, BSD-3 exceptions. |
| https://webspace.science.uu.nl/~gent0113/islam/ummalqura_introduction.htm | Opened. No licence/source/range; states date disagreements of 1-3 days with sighting. |
| https://developer.android.com/about/versions/14/changes/schedule-exact-alarms | Opened. Rules recorded. |
| https://developer.apple.com/documentation/usernotifications/... | Fetched, bodies not rendered. Nothing confirmed. |
| pub.dev: adhan_dart, timezone, flutter_local_notifications (+ licences), github batoulapps/adhan | Opened. Versions and licences recorded. |

## Findings that change the plan
- **Tanzil text may not be changed.** Search, diacritic stripping and any display tweak must run on a derived index, never an edited copy. Attribution and a tanzil.net link are required.
- **Tanzil translations are non-commercial.** Needs an owner decision on commercial status and per-translator permissions.
- **No cleared hadith or tafsir source yet.** Hadith, tafsir, audio and the Madinah Mushaf data (KFGQPC) remain `gap`.
- **Prayer-method definitions and reference timetables are unsourced.** Prayer times cannot be validated until found.
- **iOS keeps only 64 scheduled notifications** (reported by the flutter_local_notifications README, not by Apple's pages I could read). The scheduler must re-plan on app open.
- Search results were used only to find pages; no claim rests on a search snippet alone.

# Round 2 (2026-12-14, after owner answers: non-commercial, non-profit; reciters Yasser Al-Dosari, Muhammad Refaat and top reciters; name "Muslim")

| Page | Result |
|---|---|
| api-docs.quran.foundation (home, connected-apps, developer-terms) | Opened. Free API with conditions; see `quran-foundation-api`. |
| alquran.cloud/terms-and-conditions, /cdn | Opened. Personal and educational use of per-ayah audio; reciters keep copyright. |
| everyayah.com, recitations_ayat.html | Opened. Reciter list only, no terms. |
| mp3quran.net/ar | Opened. No terms text; API, Timing API pages not opened. |
| qul.tarteel.ai (home, mushaf-layout, tafsir, recitation, credits, one layout page) | Opened. No licence text; KFGQPC V2 layout "Not yet confirmed". |
| qurancomplex.gov.sa (root, /fonts) | Opened (Arabic). All rights reserved; no usage terms on fonts page. English pages 404. |
| github.com/spa5k/tafsir_api | Opened. MIT covers code only. |
| quran.com/terms-and-conditions | Opened. Personal non-commercial use only; scraping forbidden. **Do not source content from quran.com pages.** |
| sunnah.com/developers, /terms; dorar.net terms | 403. Not read. |
| github.com/AhmedBaset/hadith-json | Opened. Scraped from Sunnah.com; ISC on package; no gradings. |
| hadithapi.com, hadeethenc.com/en/home | Opened (hadeethenc page truncated, terms only from a summary). |

## Reciter availability (only what pages showed)
- Yasser Al-Dosari: EveryAyah (Yasser_Ad-Dussary 128kbps), mp3quran (full). Licence of both unknown.
- Muhammad Refaat: mp3quran only, 31 surahs; not on EveryAyah's ayah list. Likely an older recording; rights unknown. Not in any source with a stated licence.
- Alafasy, Abdul Basit, Sudais, Shuraim, Husary, Minshawi: on EveryAyah, mp3quran, and alquran.cloud (the one with stated terms).
- Maher Al-Muaiqly, Saad Al-Ghamdi: EveryAyah/mp3quran; not confirmed on alquran.cloud (its table is a sample).

## What this means
- Audio with a stated licence: alquran.cloud (personal and educational use) and Quran Foundation (via Developer Terms). Yasser and Refaat are not confirmed on either.
- Quran Foundation caches content one week unless Content Sync, which conflicts with offline-first. Needs a developer account owned by the owner.
- Hadith: nothing cleared. Realistic route: written permission from Sunnah.com (non-profit use) and/or a hadith provider. The builder will not scrape.
- Madinah mushaf layout and fonts: nothing cleared. Realistic route: written permission from the King Fahd Complex, or Quran Foundation's bundled fonts/Mushaf images under its terms.
- Tafsir: texts exist in aggregators, but per-edition licences are unread.
