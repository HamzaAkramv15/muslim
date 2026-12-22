#!/usr/bin/env python3
"""Builds assets/data/fasting_days.json: voluntary fasting days that the hadith
name, each with the hadith as confirmation.

NOTHING here is written from memory. Each entry points to a hadith number in
the pinned hadith-api editions (assets/data/hadith_manifest.json); the script
loads that hadith and checks that its English text contains the phrase listed
for it, so a wrong number fails the build. The Arabic, English, book, number
and gradings are copied exactly as the dataset has them. Titles and the
one-line statements are the builder's and are shown as unreviewed.

Dates (kind "hijri") use a date source hadith: the dataset's own translation
note gives the day of the month ("9th of Dhu'l-Hijja", "tenth of Muharram").
The "white days" (13, 14, 15) come from Abu Dawud 2449 and Tirmidhi 761
(found in Round 7); the fast of Dawud from Muslim 2730 and 2736.
Run: GUIDE_CACHE=/some/dir python3 tool/make_fasting_days.py
"""
import hashlib, json, os, re, urllib.request

_MARKS = re.compile("[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u0640]")

def excerpt_from(text, marker):
    """The verbatim tail of `text` that starts at `marker`, found ignoring
    Arabic vowel marks. Used to open a card at the words that matter instead
    of at the chain of narrators; the full text is still stored and shown."""
    stripped, idx = [], []
    for i, ch in enumerate(text):
        if not _MARKS.match(ch):
            stripped.append(ch); idx.append(i)
    flat = "".join(stripped)
    at = flat.find(_MARKS.sub("", marker))
    assert at >= 0, f"marker {marker!r} not found"
    return text[idx[at]:].strip()

CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
BOOKS = {b["id"]: b for b in MANIFEST["books"]}

def edition(book, lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-{book}.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(BOOKS[book]["files"][lang]["url"], f)
    return {h["hadithnumber"]: h for h in json.load(open(f))["hadiths"]}

# Where a card opens, per hadith: (English marker or None, Arabic marker).
MARKS = {
    ("muslim", 2750): (None, "سئل عن صوم"),
    ("muslim", 2746): ("Fasting three days every month", "ثلاث من كل شهر"),
    ("muslim", 3096): ("We were along", "كنا مع رسول الله"),
    ("bukhari", 3831): (None, "كان عاشوراء"),
    ("muslim", 2758): (None, "من صام رمضان"),
    ("bukhari", 1178): (None, "أوصاني خليلي"),
    ("muslim", 2672): (None, "نهى عن صيام"),
}

def item(book, n, phrase, claim_en, claim_ar):
    mark_en, mark_ar = MARKS.get((book, n), (None, None))
    en = edition(book, "eng")[n]
    ar = edition(book, "ara").get(n)
    assert phrase.lower() in en["text"].lower(), f"{book} {n}: {phrase!r} not in {en['text'][:120]}"
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or (ar or {}).get("grades") or [])]
    return {"book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": (ar["text"].strip() if ar else ""), "en": en["text"].strip(), "grades": grades,
            "claimEn": claim_en, "claimAr": claim_ar,
            "showEn": excerpt_from(en["text"], mark_en) if mark_en else "",
            "showAr": excerpt_from(ar["text"], mark_ar) if mark_ar and ar else ""}

# (id, kind, when, titleEn, titleAr, hadith rows, date-source rows)
# when: weekday -> {"weekday": 1..7 (Monday=1)}; hijri -> {"month": m, "day": d}
#       or {"month": m} for a whole month; none for "monthly" and "eid".
DAYS = [
    ("monday", "weekday", {"weekday": 1}, "Mondays", "يوم الاثنين",
     [("muslim", 2750, "fasting on Monday",
       "Asked about fasting on Monday, the Prophet ﷺ said it is the day on which he was born and revelation was sent down to him.",
       "سُئل النبي ﷺ عن صوم يوم الاثنين فقال إنه اليوم الذي وُلد فيه وأُنزل عليه فيه الوحي.")], []),
    ("arafah", "hijri", {"month": 12, "day": 9}, "The day of Arafah", "يوم عرفة",
     [("muslim", 2746, "day of 'Arafa",
       "He hoped that fasting on the day of Arafah would atone for the sins of the year before it and the year after it.",
       "رجا النبي ﷺ أن يكفّر صيام يوم عرفة السنة التي قبله والسنة التي بعده.")],
     [("muslim", 3096, "9th of Dhu'l-Hijja",
       "The translation of this hadith gives the morning of Arafah as the 9th of Dhu al-Hijjah.",
       "تذكر ترجمة هذا الحديث أن صباح عرفة هو التاسع من ذي الحجة.")]),
    ("ashura", "hijri", {"month": 1, "day": 10}, "The day of Ashura", "يوم عاشوراء",
     [("muslim", 2746, "day of Ashura",
       "He hoped that fasting on the day of Ashura would atone for the sins of the year before it.",
       "رجا النبي ﷺ أن يكفّر صيام يوم عاشوراء السنة التي قبله.")],
     [("bukhari", 3831, "tenth of Muharram",
       "The translation of this hadith gives Ashura as the tenth of Muharram.",
       "تذكر ترجمة هذا الحديث أن عاشوراء هو العاشر من المحرم.")]),
    ("shawwal", "hijri", {"month": 10}, "Six days of Shawwal", "ستة أيام من شوال",
     [("muslim", 2758, "six (fasts) of Shawwal",
       "Whoever fasts Ramadan and then follows it with six days of Shawwal, it is as if he fasted perpetually.",
       "من صام رمضان ثم أتبعه ستًّا من شوال كان كأنما صام الدهر.")], []),
    ("monthly", "monthly", {}, "Three days of each month", "ثلاثة أيام من كل شهر",
     [("bukhari", 1178, "fast three days every month",
       "Abu Huraira's friend, the Prophet ﷺ, advised him to fast three days every month.",
       "أوصى النبي ﷺ أبا هريرة بصيام ثلاثة أيام من كل شهر."),
      ("muslim", 2746, "Fasting three days every month",
       "Three days every month, and Ramadan to Ramadan, is like fasting perpetually.",
       "ثلاثة أيام من كل شهر ورمضان إلى رمضان هو صيام الدهر."),
      ("abudawud", 2449, "thirteenth, fourteenth and fifteenth",
       "The Prophet ﷺ commanded fasting the white days: the 13th, 14th and 15th of the month.",
       "كان النبي ﷺ يأمر بصيام الأيام البيض: الثالث عشر والرابع عشر والخامس عشر."),
      ("tirmidhi", 761, "thirteenth, fourteenth, and fifteenth",
       "To Abu Dharr: when you fast three days of a month, fast the 13th, 14th and 15th.",
       "لأبي ذر: إذا صمت من الشهر ثلاثة أيام فصم الثالث عشر والرابع عشر والخامس عشر.")], []),
    ("dawud", "pattern", {}, "The fast of Dawud (every other day)", "صيام داود (يوم وإفطار يوم)",
     [("muslim", 2730, "fast one day and did not fast the other day",
       "The fast of Dawud: he fasted one day and did not fast the next.",
       "صيام داود عليه السلام: كان يصوم يومًا ويفطر يومًا."),
      ("muslim", 2736, "Observe the fast of David",
       "To Abdullah ibn Amr, who found himself able to do more: observe the fast of Dawud, one day fasting and one day not.",
       "قال لعبد الله بن عمرو حين ذكر قدرته على أكثر: صم صوم داود، يومًا وإفطار يوم.")], []),
    ("eid", "eid", {}, "Not on the two Eids", "لا صيام في العيدين",
     [("muslim", 2672, "forbade fasting on these two days",
       "The Prophet ﷺ forbade fasting on the two days of Eid: Eid al-Adha and Eid al-Fitr.",
       "نهى النبي ﷺ عن صيام يومين: يوم الأضحى ويوم الفطر.")], []),
]

out = {"source": "hadith-api pinned commit " + MANIFEST["commit"], "days": []}
for did, kind, when, te, ta, rows, drows in DAYS:
    out["days"].append({"id": did, "kind": kind, "when": when, "titleEn": te, "titleAr": ta,
                        "hadith": [item(*r) for r in rows], "dateSource": [item(*r) for r in drows]})
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/fasting_days.json", "w", encoding="utf-8").write(raw)
open("assets/data/fasting_days.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print({d["id"]: (len(d["hadith"]), len(d["dateSource"])) for d in out["days"]})
