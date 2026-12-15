# Art direction: audit and direction

Status: proposed by the builder, 2026-12-14. Reviewed against the first redesign (`docs/screenshots/new`).

## 1. Audit: why the current design feels generic

1. **One surface, repeated.** Almost everything is a rounded white rectangle on ivory or a hairline list row. Hierarchy comes from size only, so every screen reads as the same template.
2. **Same heading formula everywhere.** Serif title, grey subtitle, row. Home, Prayer, Library, Learn and Settings are the same page with different words.
3. **Flat ground.** The page is a single flat colour. There is no paper, no tonal layering, no shadow logic, so nothing sits in front of or behind anything else.
4. **The motif is pasted on.** The star lattice fills a panel corner because panels need decoration. It has no relationship with the content it sits behind.
5. **The prayer times are a table in disguise.** Five equal columns say nothing about the day. Maghrib and Isha are 90 minutes apart and Dhuhr and Asr three hours; equal spacing hides that.
6. **The daily verse is a card.** The most editorial moment of the day is a bordered box with centred text.
7. **No content-specific personality.** Quran, prayer, learning, saved items all look alike; only the words change.
8. **Empty screens stay empty.** Learn is a list of greyed rows; Qibla is a dial and a blank page.

## 2. Direction: an illuminated margin

The product is a quiet publication about the Quran and daily worship. Its identity is **paper, ink and a margin**:

- **Paper.** A warm ivory ground with a very faint fibre grain, a slight tonal drift from top to bottom, and three clear surface levels (paper, inset, raised) instead of one card.
- **Ink.** Forest green is used as ink and as one large field per screen, never as a repeated button colour. Brass appears only on verse markers and the current moment.
- **Margin.** Publication furniture does the structural work: a margin column for references and numbers, rules between sections, pull quotes, chapter openers. This replaces card borders.
- **Geometry earns its place.** The eight-point star is drawn from the same grid on every screen but composed differently per content: a lattice fragment on a story cover, the surah-number badge, the ornament that opens a surah. It is never wallpaper.
- **Time is drawn to scale.** The prayer overview is a day line with ticks at their real clock positions and a marker for now, so the shape of the day is visible.

## 3. Typography roles

| Role | Face | Notes |
|---|---|---|
| Interface | IBM Plex Sans Arabic | small sizes, numerals tabular |
| Editorial title | IBM Plex Serif 500 | large, tight tracking, short measure |
| Editorial deck | IBM Plex Serif italic | one line under a title |
| English reading | IBM Plex Serif 400 | 17.5/1.65 |
| Arabic editorial heading | Amiri | large, generous line height |
| Quran text | Amiri Quran | only for Quran, user-adjustable size |
| Arabic reading (non-Quran) | Amiri | 24/2.0 |
| Margin and source | Plex Sans Arabic 12.5 | references, translator names, grading |

No all-caps labels, no tracked-out eyebrows.

## 4. Content-specific treatment

- **Home.** Understated greeting; day line; one editorial spread for the daily verse; a reading ribbon; a typographic index of subjects.
- **Quran.** Quiet. Paper only. Ornamented surah opener, ﴿٢﴾ end-of-ayah markers, a Study sheet that compares translations side by side. No illustrations.
- **Stories.** Cover with a large Arabic title and a lattice fragment, chapter openers, margin references, a pull quote, a diagram showing where a passage sits in its surah, and a source box at the end of every chapter. No people are depicted. Owner-supplied illustrated headers are used (see assets.md), always as mood art, never as a claim about how a place looked.
- **Hadith (later).** The Arabic narration is the visual centre; translation, source, grading, narrator and commentary have separate type roles.
- **Duas and adhkar (later).** Large Arabic, reference in the margin, repetition control.

## 5. Visual asset policy

- Every image gets a record in `docs/design/assets.md` (source, licence, retrieval date, what it shows). Until an asset has a record it is not used.
- Owner decision 2026-12-15: the owner's own AI-generated images (`docs/design/assets.md`) are the visual direction and may be used as illustrative mood art. No other AI images, and no stock photography used to fill space.
- Where a sourced image does not exist, the screen uses type, geometry drawn in code, or a diagram built from real data (for example, the position of a passage in its surah).
- Prophets and the Prophet ﷺ are never depicted.

## 6. What is not changing

Palette family, Plex and Amiri type, the dark theme, the RTL support, the five-tab navigation, all working features and the architecture. Components are extended, not replaced.

## 7. Judging the result

Each screen is compared with its predecessor and asked: could this be a generic Islamic app? Does it follow the template? Does each visual element have a reason? Real window captures of the running app are used, not only widget-test renders.
