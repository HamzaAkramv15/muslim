#!/usr/bin/env python3
"""Builds assets/data/zakat.json: the hadith behind the Zakat calculator.

The calculator's arithmetic comes from Abu Dawud 1573: when you hold 200
dirhams (silver) or 20 dinars (gold) and a year passes on them, 5 dirhams or
half a dinar is payable. Both are 2.5%. Bukhari 1447: no zakat on less than
five awaq of silver (200 dirhams). Phrases are checked against the pinned
editions; wrong numbers fail the build. The builder gives NO conversion of
dinars or dirhams to grams or money, and no ruling on what wealth counts or on
debts: see docs/sources/research-notes.md, Round 14.
Run: GUIDE_CACHE=... python3 tool/make_zakat.py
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

def item(book, n, phrases, claim_en, claim_ar):
    en = edition(book, "eng")[n]; ar = edition(book, "ara").get(n)
    for p in phrases:
        assert p.lower() in en["text"].lower(), f"{book} {n}: {p!r}"
    assert ar and ar["text"].strip()
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or ar.get("grades") or [])]
    assert not grades or not all(g["grade"] == "Daif" for g in grades)
    return {"book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": ar["text"].strip(), "en": en["text"].strip(), "grades": grades,
            "claimEn": claim_en, "claimAr": claim_ar, "showEn": "", "showAr": ""}

hadith = [
 item("abudawud", 1573, ["two hundred dirhams and one year passes on them, five dirhams are payable",
                         "till it reaches twenty dinars", "half a dinar is payable"],
      "Two hundred dirhams of silver, or twenty dinars of gold, held for a year: five dirhams, or half a dinar, is payable.",
      "من ملك مئتي درهم وحال عليها الحول ففيها خمسة دراهم، وفي الذهب عشرون دينارًا ففيها نصف دينار."),
 item("bukhari", 1447, ["no Zakat on less than five Awaq"],
      "There is no zakat on less than five awaq of silver (200 dirhams, as the hadith itself notes).",
      "لا زكاة فيما دون خمس أواقٍ من الفضة."),
]
out = {"source": "hadith-api pinned commit " + MANIFEST["commit"],
       "rate": {"numerator": 5, "denominator": 200,
                "note": "5 dirhams per 200 dirhams, and half a dinar per 20 dinars: both are 2.5%."},
       "hadith": hadith}
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/zakat.json", "w", encoding="utf-8").write(raw)
open("assets/data/zakat.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print(len(hadith))
