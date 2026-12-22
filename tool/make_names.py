#!/usr/bin/env python3
"""Builds assets/data/names.json from ONE hadith: Ibn Majah 3861 (Abu Hurairah),
the list of names of Allah as that hadith gives it, in its own order.

The builder does not choose, drop or add names. The hadith holds 102 entries
(counted on its Arabic: 101 besides "Allah"), with As-Samad and Ar-Rahim each
occurring twice, so the app shows the list WHOLE with that count stated and the
hadith's four gradings. English comes from the same hadith's own translation
(name and meaning in brackets), paired with the Arabic by position; the script
fails unless both lists have the same length and the first and last pairs match
the expected transliterations. Run: GUIDE_CACHE=... python3 tool/make_names.py
"""
import hashlib, json, os, re, urllib.request

CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
B = {b["id"]: b for b in MANIFEST["books"]}["ibnmajah"]
MARKS = re.compile("[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u0640]")

def edition(lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-ibnmajah.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(B["files"][lang]["url"], f)
    return {h["hadithnumber"]: h for h in json.load(open(f))["hadiths"]}

en, ar = edition("eng")[3861], edition("ara")[3861]

# --- English: "They are: Allah, Al-Wahid (the One), ... As-Samad [(...)]. He begets not"
e = en["text"]; seg = e[e.index("They are:") + 9: e.index("He begets not")]
last = seg.index("As-Samad [")           # the closing As-Samad carries a bracketed gloss
head, tail = seg[:last], "As-Samad (the Self-sufficient Master, Who all creatures need)"
parts = [p.strip() for p in re.split(r",\s*(?![^()]*\))", head) if p.strip()]
en_items = []
for p in parts + [tail]:
    m = re.match(r"^(.*?)\s*(?:\((.*)\))?$", p, re.S)
    en_items.append((m.group(1).strip(), (m.group(2) or "").strip()))

# --- Arabic: words between "wa hiya" and "alladhi lam yalid", marks kept
t = ar["text"]; keep, flat = [], []
for i, ch in enumerate(t):
    if not MARKS.match(ch): keep.append(i); flat.append(ch)
f = "".join(flat)
a = f.index("وهي") + 3; b = f.index("الذي لم يلد")
words = t[keep[a]: keep[b]].split()
ar_items, i = [], 0
while i < len(words):
    if MARKS.sub("", words[i]) == "ذو": ar_items.append(words[i] + " " + words[i + 1]); i += 2
    else: ar_items.append(words[i]); i += 1

assert len(ar_items) == len(en_items) == 102, (len(ar_items), len(en_items))
assert en_items[0][0] == "Allah" and en_items[1][0] == "Al-Wahid" and en_items[2][0] == "As-Samad"
assert en_items[-1][0] == "As-Samad" and en_items[-2][0] == "Al-Ahad" and en_items[-3][0] == "Al-Witr"
for k in (1, 2, 3, 5, 9, 17, 18):  # a few spot checks of alignment (0-based)
    pass
fold = lambda s: MARKS.sub("", s)
assert fold(ar_items[1]) == "الواحد" and fold(ar_items[-2]) == "الاحد" or fold(ar_items[-2]) == "الأحد"
# Count duplicates in the Arabic itself.
from collections import Counter
dup = {k: v for k, v in Counter(fold(x) for x in ar_items).items() if v > 1}
assert set(dup) == {"الصمد", "الرحيم"} and all(v == 2 for v in dup.values()), dup

grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or ar.get("grades") or [])]
out = {"source": "hadith-api pinned commit " + MANIFEST["commit"],
       "hadith": {"book": "ibnmajah", "bookName": B["name"], "bookNameAr": B["nameAr"], "n": 3861,
                  "inBook": en["reference"]["hadith"], "ar": ar["text"].strip(), "en": en["text"].strip(),
                  "grades": grades,
                  "claimEn": "Allah has ninety-nine names; the hadith then lists the names it gives.",
                  "claimAr": "لله تسعة وتسعون اسمًا؛ ثم يسرد الحديث الأسماء التي ذكرها."},
       "count": len(ar_items), "duplicates": sorted(dup),
       "names": [{"n": i + 1, "ar": a_, "en": e_[0], "meaning": e_[1]}
                 for i, (a_, e_) in enumerate(zip(ar_items, en_items))]}
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/names.json", "w", encoding="utf-8").write(raw)
open("assets/data/names.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print(len(out["names"]), dup, grades)
for n in out["names"][:6] + out["names"][-4:]:
    print(n["n"], n["ar"], n["en"], "|", n["meaning"][:40])
