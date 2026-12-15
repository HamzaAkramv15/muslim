#!/usr/bin/env python3
"""Builds assets/data/prayer_guides.json: for each prayer, hadith about its
sunnah prayers, what the Prophet (peace be upon him) recited, and reminders.

NOTHING here is written from memory. Each entry points to a hadith number in
the pinned hadith-api editions (assets/data/hadith_manifest.json); the script
loads that hadith, checks that its English text contains the phrase listed
for it (so a wrong number fails the build), and copies the Arabic, English,
book, number and the grading authorities exactly as the dataset has them.
Section titles are the builder's and are shown as unreviewed.
Run (needs the editions downloaded to GUIDE_CACHE, see below):
  python3 tool/make_prayer_guides.py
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

# (book, number, phrase that must appear in the English text)
GUIDES = {
    "fajr": {
        "sunnah": [("muslim", 1688, "better than this world"), ("bukhari", 592, "never missed two rak`at before the Fajr"), ("tirmidhi", 414, "twelve Rak'ah")],
        "recited": [("muslim", 1690, "O unbelievers"), ("abudawud", 1256, "Say, O unbelievers"), ("bukhari", 541, "60 to 100"), ("muslim", 1027, "Qaf"), ("bukhari", 891, "Tanzil")],
        "reminder": [("muslim", 1493, "protection of Allah"), ("muslim", 1482, "most burdensome")],
    },
    "dhuhr": {
        "sunnah": [("tirmidhi", 414, "Four Rak'ah before Zuhr"), ("muslim", 1694, "twelve rak'ahs"), ("bukhari", 937, "before the Zuhr prayer and two rak`at after it"), ("abudawud", 1251, "four rak'ahs in my house")],
        "recited": [],
        "reminder": [],
    },
    "asr": {
        "sunnah": [("tirmidhi", 430, "four before Al-Asr"), ("tirmidhi", 429, "four Rak'ah before Al-Asr")],
        "recited": [],
        "reminder": [("bukhari", 552, "misses the `Asr prayer")],
    },
    "maghrib": {
        "sunnah": [("bukhari", 937, "two rak`at after the Maghrib"), ("tirmidhi", 414, "Maghrib")],
        "recited": [("bukhari", 765, "at-Tur"), ("tirmidhi", 431, "Maghrib")],
        "reminder": [],
    },
    "isha": {
        "sunnah": [("tirmidhi", 414, "Isha"), ("bukhari", 1172, "`Isha'"), ("bukhari", 996, "witr")],
        "recited": [("bukhari", 7546, "Fig and the Olive")],
        "reminder": [("muslim", 1445, "delayed"), ("muslim", 1482, "most burdensome")],
    },
}
AFTER = [("muslim", 1348, "thirty-three")]  # shown for every prayer

def item(book, n, phrase):
    en = edition(book, "eng")[n]
    ar = edition(book, "ara").get(n)
    assert phrase.lower() in en["text"].lower(), f"{book} {n}: phrase {phrase!r} not in text: {en['text'][:120]}"
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or (ar or {}).get("grades") or [])]
    return {"book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": (ar["text"].strip() if ar else ""), "en": en["text"].strip(), "grades": grades}

out = {"source": "hadith-api pinned commit " + MANIFEST["commit"], "prayers": {}}
for p, secs in GUIDES.items():
    out["prayers"][p] = {k: [item(*r) for r in v] for k, v in secs.items()}
    out["prayers"][p]["after"] = [item(*r) for r in AFTER]
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/prayer_guides.json", "w", encoding="utf-8").write(raw)
open("assets/data/prayer_guides.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print({p: {k: len(v) for k, v in s.items()} for p, s in out["prayers"].items()})
