#!/usr/bin/env python3
"""Builds the hadith data the app ships or downloads, from a PINNED commit of
fawazahmed0/hadith-api (never a floating tag), and records sha256 of every file.

  - Small collections (Nawawi 40, Qudsi 40, Dehlawi 40) are merged (Arabic +
    English + grades) into assets/data/hadith/<id>.json with a .sha256 file.
  - Large books are not bundled. assets/data/hadith_manifest.json lists, for
    each, the pinned download URLs of the Arabic and English editions with the
    sha256 the app must see after downloading.
Run: python3 tool/make_hadith.py
"""
import hashlib, json, os, urllib.request

COMMIT = "df57907be35291c91ad6a6691180e22ca9920784"
BASE = f"https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@{COMMIT}"
BUNDLED = ["nawawi", "qudsi", "dehlawi"]
LARGE = ["bukhari", "muslim", "abudawud", "tirmidhi", "nasai", "ibnmajah", "malik"]
NAMES_AR = {
    "bukhari": "صحيح البخاري", "muslim": "صحيح مسلم", "abudawud": "سنن أبي داود",
    "tirmidhi": "جامع الترمذي", "nasai": "سنن النسائي", "ibnmajah": "سنن ابن ماجه",
    "malik": "موطأ مالك", "nawawi": "الأربعون النووية", "qudsi": "الأربعون القدسية",
    "dehlawi": "أربعون حديثا لشاه ولي الله الدهلوي",
}

def get(url):
    with urllib.request.urlopen(url, timeout=180) as r:
        return r.read()

info = json.loads(get(f"{BASE}/info.min.json"))
os.makedirs("assets/data/hadith", exist_ok=True)

def merged(book):
    ar = json.loads(get(f"{BASE}/editions/ara-{book}.min.json"))
    en = json.loads(get(f"{BASE}/editions/eng-{book}.min.json"))
    en_by = {h["hadithnumber"]: h for h in en["hadiths"]}
    items = []
    for h in ar["hadiths"]:
        if h["hadithnumber"] < 1:
            continue
        e = en_by.get(h["hadithnumber"], {})
        grades = [{"by": g["name"], "grade": g["grade"]} for g in (h.get("grades") or e.get("grades") or [])]
        items.append({"n": h["hadithnumber"], "ar": h["text"].strip(), "en": (e.get("text") or "").strip(),
                      "grades": grades, "book": h["reference"]["book"], "no": h["reference"]["hadith"]})
    meta = info[book]["metadata"]
    return {"id": book, "name": meta["name"], "nameAr": NAMES_AR[book], "sections": meta.get("sections", {}), "hadiths": items}

for b in BUNDLED:
    raw = json.dumps(merged(b), ensure_ascii=False, separators=(",", ":"))
    open(f"assets/data/hadith/{b}.json", "w", encoding="utf-8").write(raw)
    open(f"assets/data/hadith/{b}.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
    print(b, len(raw) // 1024, "KB")

manifest = {"commit": COMMIT, "source": "https://github.com/fawazahmed0/hadith-api", "books": []}
for b in LARGE:
    files = {}
    for lang in ("ara", "eng"):
        url = f"{BASE}/editions/{lang}-{b}.min.json"
        data = get(url)
        files[lang] = {"url": url, "bytes": len(data), "sha256": hashlib.sha256(data).hexdigest()}
    manifest["books"].append({"id": b, "name": info[b]["metadata"]["name"], "nameAr": NAMES_AR[b],
                              "sections": info[b]["metadata"].get("sections", {}), "files": files})
    print(b, files["ara"]["bytes"] // 1024, "+", files["eng"]["bytes"] // 1024, "KB")
json.dump(manifest, open("assets/data/hadith_manifest.json", "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
