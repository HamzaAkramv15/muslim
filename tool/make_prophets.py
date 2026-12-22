#!/usr/bin/env python3
"""Builds assets/data/prophets.json: for each prophet, the hadith of Sahih
al-Bukhari's Book of the Prophets (book 60) whose own text names him.

Nothing is written by the builder except the grouping rule. A hadith is listed
under a prophet only if BOTH the English translation (after the narrator line)
and the Arabic text contain his name. Every hadith is shown whole by the app with
its source. No story text, dates, genealogy or places are added: those need a
source that was not found (docs/sources/research-notes.md, Round 15).
Run: GUIDE_CACHE=... python3 tool/make_prophets.py
"""
import hashlib, json, os, re, urllib.request

CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
B = {b["id"]: b for b in MANIFEST["books"]}["bukhari"]
MARKS = re.compile("[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u0640]")
fold = lambda s: MARKS.sub("", s).replace("ا", "").replace("أ", "ا").replace("ا", "").replace("إ", "").replace("آ", "").replace("ى", "ي")

def edition(lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-bukhari.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(B["files"][lang]["url"], f)
    return {h["hadithnumber"]: h for h in json.load(open(f))["hadiths"]}

en, ar = edition("eng"), edition("ara")
# id, English, Arabic (as the Arabic text spells it, folded), English pattern
PROPHETS = [
 ("adam", "Adam", "آدم", r"\bAdam\b"),
 ("nuh", "Noah", "نوح", r"\b(Noah|Nuh)\b"),
 ("ibrahim", "Abraham", "ابراهيم", r"\b(Abraham|Ibrahim)\b"),
 ("ismail", "Ishmael", "اسماعيل", r"\b(Ishmael|Ismail)\b"),
 ("lut", "Lot", "لوط", r"\b(Lot|Lut)\b"),
 ("yusuf", "Joseph", "يوسف", r"\b(Joseph|Yusuf)\b"),
 ("ayyub", "Job", "ايوب", r"\b(Job|Ayyub)\b"),
 ("musa", "Moses", "موسي", r"\b(Moses|Musa)\b"),
 ("dawud", "David", "داود", r"\b(David|Dawud)\b"),
 ("sulaiman", "Solomon", "سليمان", r"\b(Solomon|Sulaiman)\b"),
 ("yunus", "Jonah", "يونس", r"\b(Jonah|Yunus)\b"),
 ("isa", "Jesus", "عيسي", r"\b(Jesus|Isa)\b"),
]
book = [n for n, h in en.items() if h["reference"]["book"] == 60]
assert len(book) == 154, len(book)
body = lambda t: t.split(":", 1)[-1]
out, dropped = [], []
for pid, name, aname, pat in PROPHETS:
    items = []
    for n in sorted(book):
        h, a = en[n], ar.get(n)
        if not re.search(pat, body(h["text"])): continue
        if not a or fold(aname) not in fold(a["text"]):
            dropped.append((pid, n)); continue
        grades = [{"by": g["name"], "grade": g["grade"]} for g in (h.get("grades") or a.get("grades") or [])]
        assert not grades or not all(g["grade"] == "Daif" for g in grades)
        items.append({"book": "bukhari", "bookName": B["name"], "bookNameAr": B["nameAr"], "n": n,
                      "inBook": h["reference"]["hadith"], "chapter": "Prophets",
                      "ar": a["text"].strip(), "en": h["text"].strip(), "grades": grades,
                      "claimEn": f"A hadith in Bukhari's Book of the Prophets that names {name}.",
                      "claimAr": "حديث في كتاب الأنبياء من صحيح البخاري يذكر هذا النبي.",
                      "showEn": "", "showAr": ""})
    assert items, pid
    out.append({"id": pid, "nameEn": name, "nameAr": aname_ar if (aname_ar := {
        "adam": "آدم", "nuh": "نوح", "ibrahim": "إبراهيم", "ismail": "إسماعيل", "lut": "لوط",
        "yusuf": "يوسف", "ayyub": "أيوب", "musa": "موسى", "dawud": "داود", "sulaiman": "سليمان",
        "yunus": "يونس", "isa": "عيسى"}[pid]) else "", "hadith": items})
res = {"source": "hadith-api pinned commit " + MANIFEST["commit"], "prophets": out}
raw = json.dumps(res, ensure_ascii=False, separators=(",", ":"))
open("assets/data/prophets.json", "w", encoding="utf-8").write(raw)
open("assets/data/prophets.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print({p["id"]: len(p["hadith"]) for p in out}, "English-only matches dropped:", dropped)
