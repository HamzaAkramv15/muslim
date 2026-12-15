#!/usr/bin/env python3
"""Builds assets/data/reciters_mp3quran.json from the public mp3quran.net v3 API.

Only Hafs 'an Asim recitations are kept, because the app displays the Hafs
Uthmani text and audio in another narration would not match it. The catalogue
records its retrieval date; nothing is guessed. Run:
  python3 tool/make_reciters.py
"""
import json, urllib.request, datetime

def get(lang):
    with urllib.request.urlopen(f"https://mp3quran.net/api/v3/reciters?language={lang}", timeout=60) as r:
        return json.load(r)["reciters"]

en, ar = get("eng"), get("ar")
with urllib.request.urlopen("https://mp3quran.net/api/v3/ayat_timing/reads", timeout=60) as r:
    reads = {x["folder_url"].rstrip("/") + "/": x["id"] for x in json.load(r)}
ar_by_id = {x["id"]: x for x in ar}
out = []
for r in en:
    for m in r["moshaf"]:
        name = m["name"]
        if "Hafs" not in name and "حفص" not in name:
            continue
        surahs = [int(s) for s in m["surah_list"].split(",") if s.strip()]
        arm = {x["id"]: x for x in ar_by_id.get(r["id"], {"moshaf": []})["moshaf"]}.get(m["id"])
        out.append({
            "id": f"mq.{m['id']}",
            "reciter": r["name"].strip(),
            "reciterAr": ar_by_id.get(r["id"], {}).get("name", "").strip(),
            "recitation": name.replace("Rewayat Hafs A'n Assem - ", "").strip(),
            "recitationAr": (arm or {}).get("name", "").replace("حفص عن عاصم - ", "").strip(),
            "server": m["server"],
            "timingId": reads.get(m["server"].rstrip("/") + "/"),
            "surahs": None if len(surahs) == 114 else surahs,
        })
out.sort(key=lambda e: (e["reciter"].lower(), e["recitation"]))
doc = {
    "source": "mp3quran.net API v3 (https://mp3quran.net/api/v3/reciters)",
    "retrieved": datetime.date.today().isoformat(),
    "note": "Hafs an Asim only. Recordings belong to their reciters.",
    "recitations": out,
}
with open("assets/data/reciters_mp3quran.json", "w", encoding="utf-8") as f:
    json.dump(doc, f, ensure_ascii=False, separators=(",", ":"))
print(len(out), "recitations,", len({e['reciter'] for e in out}), "reciters")
