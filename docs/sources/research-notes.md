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

# Round 3 (2026-12-16): Ramadan card and prayer history

- **Ramadan card (Prayer tab).** Shows only values the app already calculates: Fajr time labelled "Suhoor ends" and Maghrib time labelled "Iftar", for days in Hijri month 9 of the calculated Umm al-Qura calendar (registry `hijri-package`, limitation: a sighted month can differ by a day, so the card says "calculated"). It makes no ruling. The labels "Suhoor ends" and "Iftar" are the builder's plain wording: status `unreviewed`, for the owner's reviewers to check.
- **Fasting and prayer marks** are private user data on the device (tables `fast_log`, `prayer_log`). Nothing is recorded as missed, no streaks.
- **Fasting days screen (Prayer tab).** Built by `tool/make_fasting_days.py` from the pinned hadith dataset (`hadith-api-dataset`, commit df57907b..., sha256 of the Muslim and Bukhari editions checked against `hadith_manifest.json` on 2026-12-16, then each hadith opened and read). The script fails if a listed phrase is not in the hadith text. Sourced: Mondays (Muslim 2750), day of Arafah and day of Ashura (Muslim 2746), six days of Shawwal (Muslim 2758), three days of each month (Bukhari 1178, Muslim 2746), no fasting on the two Eids (Muslim 2672). Dates: Arafah is the 9th of Dhu al-Hijjah (translation note in Muslim 3096) and Ashura the tenth of Muharram (translation note in Bukhari 3831); these notes are the dataset translators', not part of the Arabic. Rights and gradings are the owner-accepted risk recorded in `hadith-api-dataset`. Titles and one-line summaries are the builder's: `unreviewed`. The dataset has no gradings for these entries, so none are shown.
- **GAP: which three days of each month** (the "white days" 13, 14, 15) were searched for in the English Bukhari and Muslim of the pinned dataset and not found there; the app says the hadith do not name the days and guesses none.
- **GAP: dates of the two Eids** and other Hijri events (Islamic New Year, Mawlid, Isra and Miraj, Nisf Sha'ban): no source opened yet, so no dates are shown. A source for the Eid dates is the next thing to look for (sighting rules differ by country).
- **GAP: any other voluntary fast** (for example Dawud's alternate-day fast was seen in Muslim 2746 but is not listed as a day).

# Round 4 (2026-12-16): Azan by Mohamed Refaat (Muhammad Rifat), searched and not found

- Searched the web for an adhan recording by Sheikh Mohamed Refaat (Muhammad Rifat, 1882-1950) with a stated licence. Opened and read: commons.wikimedia.org audio search (no results), the Arabic-name file search (one unrelated scanned book page), `Category:Muhammad_Rif'at` (3 files, all photographs), an archive.org advanced search for title words refaat/rifat adhan and the Arabic name (0 items), and en.wikipedia.org/wiki/Muhammad_Rifat (no adhan recording or audio file on the page; says most of his radio broadcasts were never recorded and a part survives on gramophone discs kept by Zakariyya Pasha Mahran).
- Press pieces found by search only (not opened as sources): his family holds about 60 hours of unreleased recordings; a Cairo station airs a Maghrib adhan attributed to him in Ramadan. Neither gives a file with reuse terms.
- **GAP: no licensed Mohamed Refaat adhan recording was found, so none is bundled and no third Azan option was added.** Taking one from an unofficial download site was not done (rights unknown; the owner's rule is no scraping and no guessing). To add it later: get a file with permission, run `tool/install_azan.sh <file> 3` after adding a voice 3 to the alert styles, and record the source here.
