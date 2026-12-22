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

## Round 5 (2026-12-16): adhkar, duas, wudu and voluntary prayers, calendar

- **Method.** `tool/make_adhkar.py` builds `assets/data/adhkar.json` and `assets/data/worship_guides.json` (each with a `.sha256` pin checked at load) from the pinned hadith-api editions (registry id `fawazahmed0-hadith-api`, owner override of 2026-12-15 applies). The editions are downloaded and their sha256 checked against `assets/data/hadith_manifest.json`. For every entry the script checks that a phrase from the hadith's English text is present (a wrong number fails the build) and copies the Arabic, English, book, number and gradings unchanged. The one-line summaries (`claimEn`, `claimAr`) are the builder's and shown as unreviewed.
- **Counts** are stored only when the English text itself contains the number word ("three times", "one hundred times"); otherwise none is shown.
- **Grading rule (applied to every entry):** the dataset's gradings are shown as given. An entry is left out only when every grading it carries is Da'if. Two candidates were dropped by this rule: Tirmidhi 2879 (Ha Mim and Ayat al-Kursi in the morning) and Ibn Majah 3283 (dua after eating). Bukhari and Muslim entries carry no gradings in the dataset and are kept.
- **Quran adhkar** (Ayat al-Kursi 2:255, 2:285-286) read the unchanged Tanzil text and name the hadith that says to recite them (Bukhari 5010, 5009).
- **GAP: scholarly differences** (number of rak'ahs of Duha and Witr, whether Witr is required, and similar): no source was opened for them. The screen states this instead of giving a view.
- **GAP: dates of the two Eids, Islamic New Year, Mawlid, Isra and Miraj, Nisf Sha'ban** (unchanged): the Hijri calendar screen shows only Ramadan (the ninth month) and the hadith-named fasting days (Arafah, Ashura, Shawwal, Mondays). It marks no Eid.
- **Dhikr of the day and the Friday card** rotate through the sourced adhkar by date. `sunnahOfDayReviewed` is false, so the card says the selection has not been reviewed. The roadmap's "reviewed entries only" cannot be met until the owner's reviewers have reviewed entries; the label is the interim state.
- **Search note.** A first Arabic search was diacritic-sensitive and wrongly found nothing for the travel dua and the rain dua; redone with vowel marks and alef/ya forms folded, it found Muslim 3275 and Tirmidhi 3446 (travel) and Bukhari 1032 (rain), now included.

## Round 6 (2026-12-16): calendar events (owner request: "all Muslim events")

- `tool/make_events.py` builds `assets/data/islamic_events.json` (sha256 pinned) from the pinned hadith editions with the same phrase checks as Round 5.
- **Owner decision 2026-12-16:** show every common event, including ones with no source, instead of leaving gaps blank. To keep the paper trail honest each event carries a status that the calendar prints: `hadith` (a hadith names it and its date), `hadith_event` (a hadith names it, the Hijri date follows the calendar or custom: Eid al-Fitr, Isra and Mi'raj, Tasu'a), `none` (no source opened: Islamic New Year, Mawlid, mid-Sha'ban; scholars differ on the last two). The reviewers can filter by this field.
- Dates found in hadith: Tarwiyah 8 Dhu al-Hijjah (Abu Dawud 1911), Day of Nahr 10 (Bukhari 369), 11 to 13 for the jamra (Muslim 3141), Arafah 9 and Ashura 10 (see Round 3), white days 13 to 15 (Abu Dawud 2449, Tirmidhi 761), Laylat al-Qadr in the odd last nights (Abu Dawud 1381) and the 27th (Muslim 1786), first ten days of Dhu al-Hijjah (Bukhari 969), the four sacred months (Bukhari 4662).
- The earlier GAP for the Eid dates is narrowed, not closed: the hadith (Tirmidhi 802) names Al-Fitr and Al-Adha by what is done on them; "1 Shawwal" and "10 Dhu al-Hijjah" are the calendar's, and the days follow moon sighting.

## Round 7 (2026-12-22): closing Phase 2 gaps

Searched the pinned hadith editions (`fawazahmed0-hadith-api`, commit df57907b..., English text of Bukhari, Muslim, Abu Dawud, Tirmidhi, Nasai, Ibn Majah, opened and read).

- **CLOSED: which three days of each month.** Abu Dawud 2449 and Tirmidhi 761 name the 13th, 14th and 15th (the white days). Added to the "Three days of each month" entry with the phrase check in `tool/make_fasting_days.py`. Gradings read in the built file: Abu Dawud 2449 Sahih (al-Albani, Abdul Hamid), Sahih Lighairihi (al-Arnaut), Daif (Zubair Ali Zai); Tirmidhi 761 Hasan Sahih (Shakir, al-Albani), Hasan (Maarouf), Isnaad Hasan (Zubair Ali Zai). Neither is Daif in every grading, so both stay. The Round 3 gap was wrong only because Bukhari and Muslim do not name them; the calendar events already used these two hadith (Round 6).
- **CLOSED: another voluntary fast.** The fast of Dawud (one day fasting, one day not) is in Muslim 2730 and 2736; added as a pattern, not a date. Summaries are the builder's: `unreviewed`.
- **STILL A GAP: scholarly differences on Duha and Witr** (how many rak'ahs, whether Witr is required). The dataset holds hadith only, no scholars' opinions. The Duha hadith the guide holds are Bukhari 1103 and Abu Dawud 1286, shown as the dataset gives them. Other Duha hadith with numbers exist in the dataset (Tirmidhi 473 and 474, Abu Dawud 1285) but are not in the guide and were not added (not graded or checked for the guide's rule). What the schools conclude is not in any opened source.
- **STILL A GAP: dates of the Islamic New Year, Mawlid, mid-Sha'ban**: unchanged (status `none` in the calendar, scholars differ).
- **Refaat azan: closed by owner.** Round 4 found no licensed file. The owner later supplied one; it is Azan 2 (registry `azan-muhammad-refaat`, owner override recorded there). Its source and rights are the owner's, `unreviewed`.
- **DEFERRED: iOS WidgetKit home-screen widget.** It cannot be built or tested on the Linux builder and hand-editing the Xcode project would risk the iOS build. Owner decision 2026-12-22: defer to Phase 5.5 (advanced widgets).

## Round 8 (2026-12-22): Phase 3 built so far

- **Verse notes (3.2/3.7).** The user's own text, kept in the `notes` table on the device (item id `quran:S:A`), shown in the Library. Not content from any source, never sent anywhere.
- **Memorisation plan (3.2).** `lib/features/hifz/hifz_plan.dart`. Divides a chosen range of one surah into daily portions of the user's chosen size and lists revision after 1, 3, 7, 14 and 30 days. The gaps are the builder's own planning choice, not a religious source; the screen says so. Missed revisions stay listed with no streak or penalty. Status: `unreviewed`.
- **Translation comparison (3.2).** Already in the verse study sheet: the ten bundled translations side by side, each with its translator.
- **Search (3.5).** Adhkar and duas are now searched with the Quran: Arabic matched with diacritics and alef forms folded on a derived string (the stored text is untouched), English by plain match on the hadith text, the builder's summary and the category title. Hadith collections and topics already have their own search in the Hadith screen. Transliteration search over adhkar is not built.
- **Links (3.6).** `lib/features/links/verse_links.dart`. Only links the data itself states: Ayat al-Kursi (2:255) and 2:285-286 link to Bukhari 5010 and 5009, the hadith that say to recite them (read from `adhkar.json`, which was built with a phrase check). Each link carries provenance class `established`, source id and status `unreviewed`. A `suggested` link would be stored but is filtered out of every view until reviewed (tested). No other link was created: the builder does not infer links between verses and hadith.
- **Tafsir (3.1).** Unchanged: texts come from the open tafsir-api dataset (MIT on the compilation, texts taken from quran.com). Per-edition rights remain unread (registry `tafsir-qul-editions`, status `gap`), and the screen says "Not reviewed". Nothing was added.
- **Hadith library (3.3).** Has the collections' own numbering and each grading with its named authority. **GAP:** narrator data and cross-references between hadith: the dataset has the narrator chain only as running text, and no cross-reference source was opened.
- **GAP: 99 Names (3.4).** Searched the pinned dataset. See registry `names-of-allah-list`: Tirmidhi 3507 is Daif in every grading; Ibn Majah 3861 has, by an Arabic count, 102 entries (101 without Allah), with As-Samad and Ar-Rahim each twice. No screen built; owner decision needed (show Ibn Majah 3861 whole with its four gradings and the count stated, or wait for the reviewers).
- **GAP: tajweed colouring and lessons, glossary (3.2, 3.4).** No annotated or glossary source with stated terms opened. Registry `tajweed-annotations`, `glossary-islamic-terms`.
- **Shared store (3.7).** Bookmarks and notes are both tables in the local database listed in the Library. The audio queue (reader playback) is still its own player state and not unified.

## Round 9 (2026-12-22): tafsir rights, pages opened

Read through the fetch tool. "Verbatim" means the page text was read; "summary" means only a model summary of the page was seen and must be re-checked before anyone relies on it.

- **github.com/spa5k/tafsir_api** (opened). Verbatim: sidebar says "MIT license" (the LICENSE text was not opened, so what it covers is unknown); "Free Tafsir API Service with different languages and translations". Its editions table names the source of each book: Al-Jalalayn from altafsir.com; Ibn Kathir (abridged), Maarif-ul-Quran and English Al-Mukhtasar from qul.tarteel.ai resources 35, 34 and 266. Summary only: most editions are generated from QUL exports; one Arabic edition (Al-Jami' Al-Wajiz) is said to be CC BY-ND 4.0.
- **quran.com/terms-and-conditions** (opened). Verbatim: content is "FOR YOUR PERSONAL, NON-COMMERCIAL USE ONLY" (1.4); no copying, derivative works or public display beyond personal non-commercial use without written consent (2.3); content is the property of Quran.com "or other third parties" (5.1); no scraping or compiling data (2.2). Tafsir is not named.
- **qul.tarteel.ai/resources/tafsir** (opened, page 1 of 5). No per-edition licence or credit lines; only "Open, verified Quran data and tools. Free for anyone building for the Quran." Its /credits and /docs/resource-tafsirs pages were not opened.
- **Result: no tafsir text has a stated licence in any page opened.** Registry `tafsir-qul-editions` stays `gap`. The app's own use is non-profit and non-commercial, which sits inside quran.com's personal non-commercial wording, but the app is not "personal use" by the user, so that is not a clearance. The screen already says the rights are not confirmed and the text is unreviewed.
- **Next step if the owner wants it cleared:** open QUL /credits and /docs/resource-tafsirs, the altafsir.com terms, and the spa5k LICENSE file; or write to Tarteel/QUL asking for permission per edition. Until then each tafsir is shown as uncleared.
- **Owner statement 2026-12-22:** the app is not commercial at all. quran.com's terms allow non-commercial use, so the credits screen now names each tafsir source and says so. This is attribution, not clearance: the per-book rights stay a `gap` until QUL's credits page, altafsir.com's terms or the spa5k LICENSE are read, or permission is obtained.

## Round 10 (2026-12-22): hadith narrators and cross-references (3.3)

Checked the fields of the pinned editions (Bukhari, Muslim, Tirmidhi, opened by code): each hadith has only `hadithnumber`, `arabicnumber` (some books), `text`, `grades` and `reference` (book and number in book). There is no narrator field and no cross-reference field. The narrator's name appears only inside the running text ("Narrated Abu Huraira:"), which the app already shows unchanged. **GAP confirmed:** structured narrator data and cross-references need a source not yet opened; the builder will not extract or invent them from the text.

## Round 11 (2026-12-22): wudu step by step

Built from the owner's mockups (see docs/design/assets.md) with content only from the pinned hadith editions, by `tool/make_wudu_steps.py` (every step names a hadith; the script fails if its English text lacks the listed phrase; sha256 pinned in `assets/data/wudu_steps.sha256`).

- Order of steps 1, 2, 3, 4, 5, 6, 8: Muslim 539 ('Uthman's wudu, which he said was the Messenger's). Its Arabic has `istanthara` for the nose (the English says "cleaned his nose"); the step says that and does not add "inhaling water".
- Counts: stored only where the hadith's words give "three times": hands, face, arms, feet. None is shown for mouth, nose, head, ears (the hadith used gives none).
- Ears (7): Nasai 102 (Hasan Sahih al-Albani and Abu Ghuddah; Hasan Zubair Ali Zai) and Tirmidhi 36 (Hasan Sahih Shakir, al-Albani, Maarouf; Sahih Zubair Ali Zai).
- After wudu (9): Abu Dawud 169 (Sahih, four graders). The words said are those of the hadith; the app writes no other dua.
- **Added after the owner's request (2026-12-22: "add them ... use the opinion everyone agrees on"):** the only statement of which acts are required that an opened source gives is the Quran itself. Quran 5:6 (Tanzil text, unchanged; Saheeh International translation) commands washing the face, washing the arms to the elbows, wiping the head and washing the feet. Those four steps carry the label "Commanded in the Quran, 5:6" and show the verse. The label is the verse's own command, not a ruling by the builder. The "Intention" card is Bukhari 1 (deeds by intentions), shown as a general hadith with a note that the app gives no wording for the intention.
- **Still NOT used, and why:** "Sunnah" or "recommended" labels for the other steps, durations (~10s), nullifiers of wudu and rule cards. The owner asked for the view everyone agrees on, but "everyone agrees" is a claim about scholarly consensus and no source for it was opened; the builder does not assert consensus. Those labels would need a cited source (a hadith for each recommended act, or a reference work stating agreement) and stay a **gap** until supplied. The screen says it gives no ruling beyond the verse.
- Titles and one-line statements are the builder's: `unreviewed`. Arabic titles follow the mockup's terms; an Arabic reviewer should check them and the generated "bismillah" in the step 1 picture.

## Round 12 (2026-12-22): Jumu'ah mode

- **What it does.** On Fridays (the date at the user's own place) Dhuhr is shown as Jumu'ah in the prayer panel, the day list, Home, and alert titles; Home gets a "Jumu'ah Mubarak" card opening a Jumu'ah screen. It is automatic, not a setting. The time shown is the calculated Dhuhr time and the screen says the user's mosque sets its own time: the builder did not look for, and does not claim, any rule linking Jumu'ah's time to the calculated one. "Jumu'ah Mubarak" is the common greeting, the builder's wording, `unreviewed`.
- **Content, all from named sources, built by `tool/make_jumuah.py`** (phrase-checked, sha256 pinned, no item Daif in every grading): Quran 62:9-10 (Tanzil text unchanged, Saheeh International); Friday as the best day (Abu Dawud 1046, Muslim 1976); the bath and perfume (Bukhari 877, 883; Abu Dawud 347); going early (Bukhari 881, 929); silence in the sermon and the two rak'ahs on entering (Bukhari 934, Muslim 2021); the hour (Bukhari 935, Tirmidhi 491); blessings on the Prophet (Abu Dawud 1531, Sahih in four gradings but Daif by Zubair Ali Zai); not fasting Friday alone (Bukhari 1985).
- **GAP: Surat al-Kahf on Friday.** No hadith saying to recite it on Friday was found in the six pinned collections; the Kahf hadith found there concern the Dajjal (Abu Dawud 4321, 4323) and the sakina (Muslim 1856, 1857). It is not in the app, and the screen says so. It is probably in collections outside the dataset (not opened).
- **GAP: the form of the Jumu'ah prayer (number of rak'ahs) and who must attend.** Not found / not given as ruling. The screen gives no ruling.
- The private checklist (five ticks) is stored on the device per Friday; nothing is counted or marked missed.

## Round 13 (2026-12-22): Names of Allah built (owner: "finish 3")

`tool/make_names.py` builds `assets/data/names.json` from Ibn Majah 3861 only. It pairs the Arabic list with the hadith's own English list (both have 102 entries; the script fails otherwise and on a failed spot-check) and states the repeats (As-Samad and Ar-Rahim twice). The screen shows the list whole with the hadith and its four gradings (Sahih al-Albani and Abd al-Baqi, Hasan Sahih al-Arnaut, Daif Zubair Ali Zai). The builder chose nothing to leave out. English meanings are the hadith translation's own words. Status `unreviewed`: the reviewers may decide to hide or replace it.

## Round 14 (2026-12-22): Zakat calculator (owner: any item, any currency)

- **Source.** Abu Dawud 1573 (200 dirhams / 20 dinars held a year: 5 dirhams / half a dinar, i.e. 2.5%; gradings Sahih by Al-Albani and Abdul Hamid, Daif by Zubair Ali Zai) and Bukhari 1447 (no zakat below five awaq of silver). `tool/make_zakat.py` checks the phrases and pins the file.
- **What 'any item, any currency' means here.** The user lists any number of items (name, quantity, value of one), so cash is 1 x amount and gold is grams x their own price per gram. The user types any three-letter currency code; the app works in that one currency and converts nothing. Because the app never converts, it supports every currency without a currency list or rates.
- **GAP: exchange rates, gold and silver prices.** They would need a live service. No trusted, licensed, checkable source was opened, and the owner's rules forbid scraping. The user supplies them.
- **GAP: the value of the nisab in grams or money, what counts as wealth, debts, jewellery, crops, livestock, trade goods.** The hadith gives dirhams and dinars; the app's conversion to grams (85 g gold, 595 g silver is commonly quoted) was NOT asserted because no opened source states it. The user types the minimum's value. The builder asserts no ruling on whether items are zakatable; the user lists what they choose.
- Nothing typed is stored.

## Round 15 (2026-12-22): sources for Phase 4 stories, Seerah, Sahaba

- **Searched (web, not scraped):** open or public-domain full texts of the Seerah (Ibn Ishaq/Ibn Hisham), the Companions (Ibn Sa'd) and the Qisas al-Anbiya. None was found with a stated free licence (see registry `seerah-and-prophet-stories-text`). Only pages the search listed were read as summaries, no page was opened in full, and nothing was downloaded: a possible lead (Weil 1864 German Ibn Ishaq, public domain by age) is recorded unverified.
- **Found and used:** the pinned Bukhari dataset already holds book 60 Prophets (3326-3488, 154 hadith), book 62 Companions (3649-3775), book 63 Ansar (3776-3948) and book 64 Maghazi (3949-4473). Built now: `tool/make_prophets.py` for book 60 (a hadith appears under a prophet only if his name is in both the English and the Arabic). Not yet built, same method possible: Companions (book 62), Ansar (63) and Maghazi (64, the expeditions), grouped by name or by the book's own chapter order.
- **Phase 4.1 governance rule (as built so far):** every item on a story screen is a whole hadith or Quran verse with its source and (when the dataset has them) gradings; the builder writes no narrative, no dates, no places, no genealogy; titles and one-line labels are `unreviewed`; unsupported detail is a stated gap on the screen.
- **What would unblock more:** a Seerah or stories text with a stated free licence (the owner or a reviewer names one), or the owner's decision to treat Bukhari books 62-64 as the Sahaba and Maghazi content.

## Round 16 (2026-12-22): full stories, owner's decision

- **Owner decision.** Told that no Seerah or prophet-stories text had a verified free licence, the owner chose to use the best source in the best way possible at the owner's own risk.
- **Source chosen.** Ibn Kathir, *Stories of the Prophets*, English PDF from the Internet Archive item `stories-of-the-prophets-by-ibn-kathir-english-pdf` (228 pages, 29 chapters from Adam to Muhammad). Reasons: it is by an author widely trusted, covers the prophets and a Seerah chapter, and its PDF text layer is clean. Weaknesses recorded: translator unknown, uploader unofficial, a retelling that does not grade reports, includes reports from earlier peoples, gives dates the builder cannot confirm.
- **OCR check.** The Archive's OCR text file has about 3% damaged words ('whieh', 'plaee', '7 know'). It was NOT used. The PDF's own text layer was used: 114,000 words, unknown words are only names, transliterations and one typo of the original ('disbeliveers', kept).
- **Method.** `tool/make_stories.py` cuts the 29 chapters at their headings, removes the 'www.islambasics.com' footer, re-flows lines into paragraphs and marks short unpunctuated lines as sub-headings; it asserts the words are identical to the PDF's.
- **Still gaps:** Sahaba and scholars (a Bukhari-based Sahaba screen from books 62-63 is possible), maps, family trees, timelines, an Arabic edition of the stories, and checking this translation's Quran quotations (they use a Hilali-Khan style translation, not Saheeh International as elsewhere in the app).

## Round 17 (2026-12-22): Companions, their mawaqif, and verses and hadith inside the stories

- **Owner asks:** Sahaba with their mawaqif, everything, and stories about them; and verses of Quran and hadith placed in the stories at their parts.
- **Companions hadith (`tool/make_sahaba.py`).** 36 Companions, 636 hadith from Bukhari 61-64, Muslim 32 and 44, Tirmidhi 49. Groups follow the book only (virtues / incidents); name must be in both English and Arabic text. Weaknesses are in the registry entry.
- **Stories of the Companions.** Source found by an Internet Archive query: Khalid Muhammad Khalid, Men Around the Messenger, 60 Companions. Its PDF text layer is clean and states a copyright-free-if-unaltered notice (compiler's). It does not cover Abu Bakr, Umar, Uthman and Ali (the author wrote separate books); for those four the app has only the hadith. Companion women (other than the mentions in hadith) are not in this book.
- **Verses in the stories.** Both books cite verses, so the build places each cited passage (Tanzil Arabic, Saheeh International) right after the citing paragraph. The Ibn Kathir book uses '(Ch 2:30-39 Qur'an)', the Khalid book '(2:30)'. 237 + 55 placed. References are dropped when out of range (the Ibn Kathir book cites 12:133, which does not exist; the Khalid book 33:90, also not a verse) or when the paragraph and the verse's translation share no word of six letters (13 + 11 dropped, listed by the script). A dropped reference is not shown: it may be a valid reference whose quotation uses different words.
- **Hadith in the stories.** A hadith card is attached after a paragraph only if the paragraph's quoted text shares at least ten identical 8-word runs with exactly one hadith of the six collections and at least twice as many as any other. 19 in Ibn Kathir, 1 in Khalid. Paragraphs that cite a Quran verse are skipped, as a hadith can simply quote the verse. The book's many other hadith quotations carry no match and have no card.
- **Still gaps:** stories of Abu Bakr, Umar, Uthman and Ali and of the women Companions (no source opened), a translation or Arabic version of the story books, maps, trees, timelines.

## Round 18 (2026-12-22): caliphs, women, and the mockup's story and Zakat design

- **Owner asks:** fix the gaps, add women, check and review; stories for Abu Bakr, Umar, Uthman and Ali are a must. Then the owner added new mockup sheets for Stories and the Zakat calculator and asked that everything match the theme.
- **Caliphs.** Internet Archive search found no Khalid caliph books by title. Found *Biographies of the Rightly-Guided Caliphs* (Dar Al-Manarah, 2001). Three uploads were compared. The PDF text layer of the first upload had scrambled word order ('quotes the Anas, may Allah Prophet'), the islamdetailed upload's PDF layer had spaced letters (1,854 hits), and its Archive OCR text (`*_djvu.txt`) read in correct order, so that was used. All three have about 3% damaged or unusual words, so the edition line says the text is OCR. The book cites Quran verses by name, with no numbers, so no verse is placed.
- **Women.** *Women Around the Messenger* (Qutb), PDF text layer clean. Chapters are found by their printed headings (a table in `tool/make_more_stories.py`; the list pages that print the names before each group are skipped). 34 chapters in four groups.
- **Companions hadith for women.** Added Hafsa, Umm Salama, Zaynab bint Jahsh, Sawda, Juwayriya, Maymuna, Umm Habiba, Umm Sulaym (Asma bint Abi Bakr had no hadith where the name occurs in both texts and was dropped). Ruqayyah, Umm Kulthum and Zaynab bint Muhammad were not added: the Arabic form of Ruqayyah also means the incantation (ruqya) and Umm Kulthum and Zaynab are shared by several women, so a name match would be wrong.
- **Mockup.** The sheets are cropped into `assets/images/art/` (decorative, background made transparent for the Zakat icons). The Yunus-on-the-whale picture was NOT used: it shows a prophet's face. The design's invented content was not copied either: the story titles (Traveler and the Olive Tree), 'Audio Available', category chips and read times of its own; the app shows only real chapters, computed read times and section counts. Thumbnails are mood art, with the Ark only on Nuh.
- **Gaps still open:** audio narration (no source or licensed recording); maps, family trees and timelines (no source); an Arabic edition of the story books; Quran verses in the caliphs book; Asma bint Abi Bakr, Ruqayyah, Umm Kulthum and Zaynab bint Muhammad hadith pages; the mockup's higher-resolution art (the sheets are 864 px wide, so icons are about 130 px).

## Round 19 (2026-12-22): Arabic editions, story art, Zakat sources

Owner rule now: find, get and use sources whatever their licence; the owner carries the consequences (recorded as owner_override on each entry).

- Ibn Kathir, Qisas al-Anbiya: typed Arabic on ar.wikisource.org (parts 1 and 2) opened and downloaded with action=raw. Cut into the English chapter ids by heading line (tool/make_arabic_stories.py). Shamela book 932 also has it, with diacritics, but no bulk export.
- Khalid Muhammad Khalid, Rijal Hawl al-Rasul: Shamela 9835 pages 1-412 fetched with curl (typed text); the Archive OCR copies were worse and were not used.
- Women Around the Messenger (Arabic): no typed copy found (Shamela, Islamweb, Waqfeya, Wikisource searched). The Internet Archive scan 20200429_20200429_0107 is the same book (the Umm Ma'bad opening matches the English); its own OCR was damaged, so the 465 pages were read again with Tesseract 5 (ara, tessdata_best, 300 dpi). Still OCR; the app says so.
- Caliphs (Arabic): no Arabic twin of the Dar Al-Manarah compilation found. Al-Suyuti's Tarikh al-Khulafa (Shamela 11995, one of that book's named sources) is used for the same five people and labelled as a source text, not a translation.
- Vignettes: 160 tiles cropped from the owner's grids and enlarged 4x with EDSR (a deterministic super-resolution model; plain resizing was blurry and blocky). Grid 6 skipped (number badges).
- Zakat: Islam Q&A 64 and Islamweb 185563 and 135564 opened; gaps "nisab in grams" and "debts" resolved; the cash-nisab disagreement stays visible in the app.

Audio narration (2026-12-22): no recordings of these books were found that could be matched to the chapters, so the reader has a Listen button that uses the device's own text-to-speech voice (flutter_tts; Arabic and English, depending on the voices installed; the app says so when none is). Nothing is recorded or downloaded by the app.

Hadith pages for Asma bint Abi Bakr, Ruqayyah, Umm Kulthum and Zaynab (the Prophet's daughters) searched again 2026-12-22 in Bukhari 61-64, Muslim 32 and 44, Tirmidhi 49: the only hit by name is Bukhari 3828, which she narrates (about Zaid ibn Amr), not about her; no hadith names Ruqayyah or the daughters Umm Kulthum and Zaynab in these books (Bukhari 3729 only mentions "Zainab" inside a Fatimah text). So no page is made for them; this is a result, not a skipped step.

Caliphs timeline (2026-12-22): years of rule shown on the caliphs list are copied from the section headings of As-Suyuti's Tarikh al-Khulafa (Shamela 11995): Abu Bakr 11-13, Umar 13-23, Uthman 23-35, Ali 35-40, Umar ibn Abd al-Aziz 99-101 AH.
