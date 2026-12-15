# Deliverable C: Multilingual Architecture

Status: draft, `unreviewed`. Source ids from `docs/sources/registry.yaml`.

## Language strategy
Foundation supports many locales; release order is Arabic and English first (Phase 1), then one language at a time after native review (Phase 4+). A language is "ready" only after a native speaker and, for religious text, a religious reviewer sign off. Machine translation is never a publishing step.

## Interface localisation
- Flutter `flutter_localizations` with ARB files (`lib/l10n/app_<locale>.arb`) and generated code via `l10n.yaml`. ICU plural/select messages for plural rules.
- No layout assumes English: use directional (start/end) alignment, no fixed-width text boxes, test with long German and short Chinese-length strings, test text scale up to 200%.
- Arabic UI is a first-class locale, not a retrofit: RTL widget tests exist from the first screen (Task 8).
- Numerals, dates and number formats come from `intl` locale data; the user may choose Western or Arabic-Indic digits independently of the language.

## Content-language preferences
Separate settings, each stored independently: interface, Quran translation(s), Arabic display, tafsir, hadith, adhkar translation, transliteration, audio reciter, educational content. A change to one never changes another.

## Translation provenance model
Table `translation`: id, work_id, language, translator, edition, source_id, completeness, licence, reviewer, review_status. Each translated text row points at its translation and at the original item. Original Arabic is never replaced.

## Arabic typography
Quran text is shown in the unmodified source string (`tanzil-quran-uthmani`); the font must support Uthmani marks. Font choice and licence: `arabic-fonts` is a **gap**; no font is bundled until its licence is read. Fallback is the system font with a shaping warning.

## Transliteration
Stored as a separate, labelled layer tied to the source text, with the chosen standard named in metadata. Never shown as a replacement for Arabic.

## Cross-language search
Per-language search indexes built offline from stored text: Arabic normalised index (diacritics and letter variants folded) separate from displayed text; transliteration variants table; reference parsing (`2:255`); topic tags that are curated and sourced. Results show language and source. Cross-language results come only through reviewed topic links or indexed translations, never live AI translation.

## Native-language QA
Per language checklist: translation correctness, RTL/LTR, typography, line breaks, numerals, dates, search, screen-reader language tags, overflow, cultural suitability. Findings stored with the reviewer name.
