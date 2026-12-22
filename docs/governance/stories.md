# Story governance (Phase 4.1)

Rules for everything on the Prophets, Stories and (later) Sahaba screens.

## Source classes

Every story item belongs to one class, and the screen says which.

| Class | What it is | Where it appears |
|---|---|---|
| Quran | A verse, Tanzil text and a named translation | Jumu'ah, Wudu, verse sheets |
| Hadith | A whole hadith with book, number and the dataset's gradings (always shown with the grader's name) | Prophets screen |
| Retelling | A scholar's narrative (now: Ibn Kathir, Stories of the Prophets) mixing the classes above with reports from earlier peoples, not graded | Stories screen |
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
