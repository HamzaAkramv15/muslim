#!/usr/bin/env python3
"""Builds assets/data/wudu_steps.json: the nine steps of wudu, each tied to a
hadith in the pinned hadith-api editions (assets/data/hadith_manifest.json).

Nothing is written from memory. For every step the script loads the hadith and
checks that its English text contains the phrase listed, so a wrong number
fails the build. The Arabic, English, book, number and gradings are copied as
the dataset has them. Titles and one-line statements are the builder's
(unreviewed). A count ("3 times") is stored only when the hadith's own words
give it; otherwise it is null. No ruling is made: the labels fard, sunnah,
duration and the mockup's intention card are NOT used, because no opened
source supplied them (see docs/sources/research-notes.md, Round 11).
The verse 5:6 is copied unchanged from the pinned Tanzil text and the
Saheeh International translation bundled with the app; the script checks the
command words in both. Steps whose act the verse names (face, arms, head, feet)
carry it; no step is called "obligatory" by the builder, the verse's own words
are shown. The intention card is Bukhari 1, shown as what it says (about
intentions in general, not about wudu in particular).
Run: GUIDE_CACHE=/some/dir python3 tool/make_wudu_steps.py
"""
import hashlib, json, os, urllib.request

CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
BOOKS = {b["id"]: b for b in MANIFEST["books"]}

def edition(book, lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-{book}.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(BOOKS[book]["files"][lang]["url"], f)
    return {h["hadithnumber"]: h for h in json.load(open(f))["hadiths"]}

def item(book, n, phrase, claim_en, claim_ar):
    en = edition(book, "eng")[n]
    ar = edition(book, "ara").get(n)
    assert phrase.lower() in en["text"].lower(), f"{book} {n}: {phrase!r} not in {en['text'][:120]}"
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or (ar or {}).get("grades") or [])]
    return {"book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": (ar["text"].strip() if ar else ""), "en": en["text"].strip(), "grades": grades,
            "claimEn": claim_en, "claimAr": claim_ar, "showEn": "", "showAr": ""}

U = ("muslim", 539)  # 'Uthman's wudu, the order of the steps
def u(phrase, en, ar): return item("muslim", 539, phrase, en, ar)

# (id, titleEn, titleAr, bodyEn, bodyAr, count, hadith rows)
STEPS = [
 ("hands", "Washing the hands", "غسل الكفين",
  "Water is poured over the hands and they are washed, three times.",
  "يُصبّ الماء على اليدين وتُغسلان ثلاث مرات.", 3,
  [u("poured water over his hands three times",
     "'Uthman poured water over his hands three times and washed them.",
     "صبّ عثمان الماء على يديه ثلاث مرات وغسلهما.")]),
 ("mouth", "Rinsing the mouth", "المضمضة",
  "Water is taken with the right hand and the mouth is rinsed.",
  "يؤخذ الماء باليد اليمنى ويُتمضمض به.", None,
  [u("rinsed his mouth",
     "He put his right hand in the vessel and rinsed his mouth.",
     "أدخل يده اليمنى في الإناء وتمضمض.")]),
 ("nose", "Cleaning the nose", "تنظيف الأنف (الاستنثار)",
  "The nose is cleaned. The hadith's Arabic word is istanthara.",
  "يُنظَّف الأنف؛ والكلمة الواردة في الحديث «استنثر».", None,
  [u("cleaned his nose",
     "He then cleaned his nose.",
     "فمضمض واستنثر.")]),
 ("face", "Washing the face", "غسل الوجه",
  "The face is washed three times.",
  "يُغسل الوجه ثلاث مرات.", 3,
  [u("washed his face three times",
     "He washed his face three times.", "غسل وجهه ثلاث مرات.")]),
 ("arms", "Washing the arms to the elbows", "غسل اليدين إلى المرفقين",
  "The hands and arms are washed up to the elbow, three times.",
  "تُغسل اليدان إلى المرفقين ثلاث مرات.", 3,
  [u("hands up to the elbow three times",
     "He washed his hands up to the elbow three times.",
     "غسل يديه إلى المرفقين ثلاث مرات.")]),
 ("head", "Wiping the head", "مسح الرأس",
  "The head is wiped.",
  "يُمسح الرأس.", None,
  [u("wiped his head", "He then wiped his head.", "ثم مسح رأسه.")]),
 ("ears", "Wiping the ears", "مسح الأذنين",
  "The ears are wiped, the inside with the forefinger and the outside with the thumb.",
  "تُمسح الأذنان: باطنهما بالسبابة وظاهرهما بالإبهام.", None,
  [item("nasai", 102, "the inside with his forefinger and the outside with his thumb",
        "He wiped his head and ears, the inside with the forefinger and the outside with the thumb.",
        "مسح رأسه وأذنيه: باطنهما بالسبابة وظاهرهما بالإبهام."),
   item("tirmidhi", 36, "wiped his head and his ears",
        "The Prophet ﷺ wiped his head and his ears, the outside and the inside of them.",
        "مسح النبي ﷺ رأسه وأذنيه ظاهرهما وباطنهما.")]),
 ("feet", "Washing the feet", "غسل الرجلين",
  "The feet are washed three times.",
  "تُغسل الرجلان ثلاث مرات.", 3,
  [u("washed his feet three times",
     "He then washed his feet three times.", "ثم غسل رجليه ثلاث مرات.")]),
 ("dua", "After wudu", "الدعاء بعد الوضوء",
  "After wudu the words of the hadith are said.",
  "يُقال بعد الوضوء ما ورد في الحديث.", None,
  [item("abudawud", 169, "I bear witness that there is no deity except Allah",
        "Whoever performs wudu well and then says: I bear witness that there is no deity except Allah, He has no associate, and I bear witness that Muhammad is His servant and His Messenger, the eight doors of Paradise are opened for him.",
        "من توضأ فأحسن الوضوء ثم قال الشهادتين فُتحت له أبواب الجنة الثمانية.")]),
]

def line(path, key):
    for l in open(path, encoding="utf-8"):
        if l.startswith(key + "|"):
            return l.rstrip("\n").split("|", 2)[2]
    raise AssertionError(key)

VERSE_AR = line("assets/data/quran-uthmani.txt", "5|6")
VERSE_EN = line("assets/data/translations/en.sahih.txt", "5|6")
assert "فَٱغْسِلُوا۟ وُجُوهَكُمْ" in VERSE_AR and "ٱلْكَعْبَيْنِ" in VERSE_AR
assert "wash your faces and your forearms to the elbows and wipe over your heads and wash your feet to the ankles" in VERSE_EN
IN_VERSE = {"face", "arms", "head", "feet"}
INTENTION = item("bukhari", 1, "depends upon the intentions",
                 "Deeds are rewarded according to the intentions behind them.",
                 "الأعمال بالنيات، ولكل امرئ ما نوى.")

out = {"source": "hadith-api pinned commit " + MANIFEST["commit"], "steps": []}
for i, (sid, te, ta, be, ba, count, rows) in enumerate(STEPS, 1):
    out["steps"].append({"id": sid, "n": i, "titleEn": te, "titleAr": ta, "bodyEn": be, "bodyAr": ba,
                         "count": count, "inVerse": sid in IN_VERSE, "hadith": rows})
out["verse"] = {"surah": 5, "ayah": 6, "ar": VERSE_AR, "en": VERSE_EN,
                "translation": "Saheeh International (bundled en.sahih)",
                "note": "Arabic copied unchanged from the pinned Tanzil text."}
out["intention"] = INTENTION
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/wudu_steps.json", "w", encoding="utf-8").write(raw)
open("assets/data/wudu_steps.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print([(s["id"], len(s["hadith"]), s["count"]) for s in out["steps"]])
