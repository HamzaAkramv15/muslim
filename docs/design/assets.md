# Visual assets

Supplied by the owner on 2026-12-14 in `mockup/` (originals kept there; the app uses the resized WebP copies in `assets/images/`). All are **AI-generated (Google Gemini) by the owner**, so there is no third-party licence to clear; the owner decides how they are used. Status of every item: `unreviewed`.

Rules for use:
- All scenes are **illustrative mood art, never presented as a historical or documentary depiction** of a place or event (a story card may not imply "this is what it looked like").
- No Prophet, Companion or angel is depicted. Small distant travellers in a scene are allowed; if a reviewer objects to any image it is removed.
- Calligraphy sheet: generated Arabic. Phrases are common formulas, but spelling and ligatures must be checked by an Arabic reviewer before any phrase is used in the UI.

| File | Shows | Intended use |
|---|---|---|
| scenes/courtyard_arch_mosque.webp | mosque courtyard seen through an arch, day | Home header |
| scenes/arch_sunset_plaza.webp | arcade and domed mosque at sunset | Home / Qibla backdrop |
| scenes/desert_ruins_oasis.webp | desert gates and palms, no people | Learn header, Stories |
| scenes/desert_city_dusk.webp | desert city with minarets | Story cards |
| scenes/arch_night_lanterns.webp | night interior with lanterns | Dark mode / Isha backdrop |
| scenes/watercolor_courtyard.webp | watercolour courtyard | Learn header |
| scenes/watercolor_caravan.webp | watercolour caravan to a walled town (small riders) | NOT used for any Prophet-related title (it shows people); generic travel art only |
| frames/paper_frame_cream.webp | cream lattice page frame with arches | Light page background |
| frames/green_arch_frame.webp | green and gold mihrab frame | Dark Quran page background |
| frames/green_cover_gold.webp | green and gold cover ornament | Mushaf cover / splash |
| sheets/story_cards.webp | four story-card references (Yusuf, Musa, Hijrah, Badr) | design reference; crop before use |
| sheets/calligraphy.webp | 12 calligraphy pieces | crop individually, reviewer-check text |
| sheets/ui_ornaments.webp, ornament_kit.webp | compass dial, dividers, frames, badges, corners | to be redrawn as SVG/code |
| sheets/icons_line.webp | line icon set | to be redrawn as SVG icon font |
| ../target-mockup.png | the owner's target design, 8 screens | the visual spec |

`mockup/Gemini_Generated_Image_g2ayijg2ayijg2ay.jpeg` is a byte-identical duplicate and was not imported.

Prophet rule: only scenes WITHOUT people may sit behind prophet-related titles. sheets/story_cards.webp and scenes/watercolor_caravan.webp show figures: reference only, not used in the app.

## Added 2026-12-15 (second and third batch, owner-supplied, AI-generated, status unreviewed)

| File | Shows | Use |
|---|---|---|
| frames/bg_app_light.webp, bg_app_dark.webp | cream and deep-green geometric lattice paper | app-wide page background (not on Mushaf reader or Qibla) |
| frames/mushaf_frame_light.webp, mushaf_frame_dark.webp | ornamented Mushaf page frames with top and bottom banners | planned for the Mushaf reader (not yet wired) |
| frames/bg_arch_light.webp, bg_arch_dark.webp, arch_medallion_*.webp | arched lattice pages | reserved, unused (tried as global background and reverted at owner request) |
| scenes/kaaba_cream_page.webp, kaaba_night.webp | Kaaba courtyard on a framed page, light and night | Qibla backdrop |
| scenes/kaaba_illustration.webp | crop of the Kaaba illustration from sheets/kaaba_cards.webp | Prayer screen Qibla row thumbnail |
| scenes/night_arch_crescent.webp | night mosque under a crescent | Home header in dark theme |
| scenes/library_interior.webp | domed library with readers (people, not prophets) | Library header |
| scenes/village_street.webp | village street with a few people (not prophets) | Settings and Licences header |
| sheets/*.webp (brand_overview, ornaments_gold, dark_ui_kit, dark_components, light_components, nav_components, kaaba_cards) | design reference sheets | reference only; elements redrawn in code, never cropped as-is |

## Added 2026-12-22 (wudu guide, owner-supplied, AI-generated, status unreviewed)

Source files in `mockup/` (Gemini_Generated_Image_1ee851cf…, 4bd697eb…, 86d4c6b3…, 984377fa…, 6f98a4e4…): full-screen design mockups of a nine-step wudu guide in light and dark, plus a sheet of components (`6f98a4e4…`, not yet used). The app uses the nine step illustrations, cropped (487x270) from the light mockups into `assets/images/wudu/step1.webp` … `step9.webp`.

| Step | File | Source mockup |
|---|---|---|
| 1 hands | step1 | 1ee851cf…1591 |
| 2 mouth | step2 | 1ee851cf…1592 |
| 3 nose | step3 | 86d4c6b3…f0 |
| 4 face | step4 | 4bd697eb…629 |
| 5 arms | step5 | 1ee851cf…1593 |
| 6 head | step6 | 86d4c6b3…f01 |
| 7 ears | step7 | 86d4c6b3…f02 |
| 8 feet | step8 | 1ee851cf…159 |
| 9 dua | step9 | 86d4c6b3…f03 |

Rules: the pictures are illustrations of the action, not part of any source, and the screen says so. They show an unnamed person washing, not a Prophet or Companion. Step 1 contains generated Arabic ("bismillah"): spelling and form need an Arabic reviewer before it stays. Mockup text (fard/sunnah labels, "~10s" durations, "Spiritual Intention" card, the instruction sentences) is layout only and was NOT used as content: see research-notes Round 11.
