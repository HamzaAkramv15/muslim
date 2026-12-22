# Story governance (Phase 4.1)

Rules for everything on the Prophets, Stories and (later) Sahaba screens.

## Source classes

Every story item belongs to one class, and the screen says which.

| Class | What it is | Where it appears |
|---|---|---|
| Quran | A verse, Tanzil text and a named translation | Jumu'ah, Wudu, verse sheets |
| Hadith | A whole hadith with book, number and the dataset's gradings (always shown with the grader's name) | Prophets screen |
| Retelling | A scholar's or author's narrative (now: Ibn Kathir, Stories of the Prophets; Khalid Muhammad Khalid, Men Around the Messenger) mixing the classes above with reports from earlier peoples, not graded | Stories screens |
| Placed Quran verse / hadith | A verse the book itself cites, or a hadith whose wording the book quotes (exact-wording match), shown after the paragraph | Stories screens |
| Builder label | A title or one-line note written by the builder | Always `unreviewed` |

## Rules

1. The builder writes no story, date, place or genealogy. Narrative text is only ever a source's own words.
2. A retelling is never presented as established fact: each chapter carries the source card (title, author, edition) and a note that the book does not grade its reports.
3. Text is changed only in layout (line breaks, footers). `tool/make_stories.py` proves word-for-word identity with the source file.
4. A hadith is listed under a prophet only if his name is in both the Arabic and the English text. Hadith whose every grading is Daif are left out.
5. Rights: where a text has no verified free licence, the owner's written decision is recorded in `docs/sources/registry.yaml` (`owner_override`).
6. Maps, family trees and timelines are not built until a source for them is opened.

## Reviewer trail

Everything here is `unreviewed`. The reviewers should check, in order: the Ibn Kathir text (translation, Quran quotations, dates, reports from earlier peoples), the Bukhari groupings, then the builder's labels.

## Placement rules (added with the Companions)

- A Quran verse is placed only where the book cites its number. Out-of-range or unmatched references are dropped, never corrected by the builder.
- A hadith is placed only on an exact-wording match with one dominant hadith; the card says so. Ambiguous quotes get no card.
- Companions' hadith are grouped by the book they sit in (virtues versus expeditions), never by the builder's judgement of their content.

## Four story books, and artwork (added 2026-12-22)

- Books: Ibn Kathir (prophets), Khalid (Companions), Biographies of the Rightly-Guided Caliphs (OCR), Qutb (women). Each has its own registry entry with the owner's decision and the rights status.
- OCR text is allowed only when no text layer exists, and the edition line then says so. Lines of OCR noise from Arabic script may be dropped by the builder, and the count is printed; no word of readable text is corrected.
- Verses are placed only where the book gives a number. The caliphs book gives names only, so none are placed.
- Artwork: decorative, never a depiction of a prophet or a Companion. The mockup picture of Yunus on a whale was not used for that reason. Thumbnails are mood art and are not claimed to illustrate the chapter, except the Ark on Nuh.
- Nothing from the mockup that the app cannot back is shown (invented story titles, audio, categories).
