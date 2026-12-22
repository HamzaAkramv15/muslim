#!/usr/bin/env python3
"""Builds assets/data/stories_ar.json (+ .sha256) from the Arabic Wikisource
text of Ibn Kathir's Qisas al-Anbiya (parts 1 and 2), cut into the same chapter
ids as the English book. The words are Wikisource's own; only wiki markup is
removed ({{صل}} becomes ﷺ, Quran braces become ornate brackets).

Env: AR_PART1, AR_PART2 = raw wikitext of ar.wikisource.org
  قصص_الأنبياء_لابن_كثير/الجزء_الأول and /الجزء_الثاني (action=raw).
"""
import hashlib, json, os, re

P1 = open(os.environ["AR_PART1"], encoding="utf-8").read().split("\n")
P2 = open(os.environ["AR_PART2"], encoding="utf-8").read().split("\n")

# chapter id -> list of (part, first line, end line), 1-based, end exclusive.
# Lines are the "===heading===" lines of the Wikisource text.
R = {
 "adam": [(1, 14, 555)], "idris": [(1, 555, 577)], "nuh": [(1, 577, 617)],
 "hud": [(1, 617, 791)], "salih": [(1, 791, 941)], "ibrahim": [(1, 941, 1670)],
 "lut": [(1, 1670, 1798)], "shuaib": [(1, 1798, 1966)],
 "ismail": [(1, 1966, 2008)], "ishaq": [(1, 2008, 2082)],
 "yaqub": [(1, 2082, 2110)], "yusuf": [(1, 2110, 2553)],
 "ayyub": [(1, 2553, 2635)], "dhulkifl": [(1, 2635, 2677)],
 "yunus": [(1, 2769, 10**9)],
 "musa": [(2, 15, 1460)],
 "elyas": [(2, 1460, 1706), (2, 1744, 1766)], "hizqeel": [(2, 1706, 1744)],
 "shammil": [(2, 1766, 1822)], "dawud": [(2, 1822, 1963)],
 "sulaiman": [(2, 1963, 2141)], "shia": [(2, 2141, 2165)],
 "aramaya": [(2, 2165, 2211)], "daniel": [(2, 2211, 2247)],
 "uzair": [(2, 2247, 2315)], "zakariyah": [(2, 2315, 2429)],
 "yahya": [(2, 2429, 2457)], "isa": [(2, 2457, 10**9)],
}
TITLES = {"adam": "آدم", "idris": "إدريس", "nuh": "نوح", "hud": "هود", "salih": "صالح",
 "ibrahim": "إبراهيم الخليل", "ismail": "إسماعيل", "ishaq": "إسحاق", "yaqub": "يعقوب",
 "lut": "لوط", "shuaib": "شعيب", "yusuf": "يوسف", "ayyub": "أيوب", "dhulkifl": "ذو الكفل",
 "yunus": "يونس", "musa": "موسى", "hizqeel": "حزقيل", "elyas": "إلياس والخضر واليسع",
 "shammil": "شمويل", "dawud": "داود", "sulaiman": "سليمان", "shia": "شعياء",
 "aramaya": "إرميا وخراب بيت المقدس", "daniel": "دانيال", "uzair": "العزير",
 "zakariyah": "زكريا", "yahya": "يحيى", "isa": "عيسى ابن مريم"}
EN = json.load(open("assets/data/stories.json"))["chapters"]


def clean(s):
    s = s.replace("{{صل}}", "ﷺ")
    s = re.sub(r"\{\{[^}]*\}\}", "", s)
    s = re.sub(r"\[\[(?:[^\]|]*\|)?([^\]]*)\]\]", r"\1", s)
    s = s.replace("'''", "").replace("''", "")
    s = s.replace("{", "﴿").replace("}", "﴾")
    return re.sub(r"[ \t]+", " ", s).strip()


chapters = []
for c in EN:
    if c["id"] not in R:
        continue
    blocks, title = [], None
    for part, a, b in R[c["id"]]:
        lines = (P1 if part == 1 else P2)[a - 1:b - 1]
        for ln in lines:
            if not ln.strip() or ln.startswith("[[تصنيف"):
                continue
            m = re.match(r"^=+\s*(.*?)\s*=+\s*$", ln)
            if m:
                h = clean(m.group(1))
                if h in ("فصل",):
                    continue
                title = title or h
                blocks.append({"t": "h", "s": h})
            else:
                t = clean(ln)
                if t:
                    blocks.append({"t": "p", "s": t})
    # a chapter opening with a heading that is just its title: keep it as title
    if blocks and blocks[0]["t"] == "h":
        blocks = blocks[1:]
    chapters.append({"id": c["id"], "titleEn": "قصة " + TITLES[c["id"]], "prophetId": c.get("prophetId"), "blocks": blocks})

out = {"book": {
    "title": "قصص الأنبياء",
    "author": "ابن كثير",
    "edition": "النص العربي من ويكي مصدر (ar.wikisource.org)، الجزء الأول والثاني؛ مأخوذ من طبعة مطبوعة؛ بلا تشكيل",
    "via": "https://ar.wikisource.org/wiki/قصص_الأنبياء_لابن_كثير",
    "pdfSha256": "", "pdfPages": 0}, "chapters": chapters}
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/stories_ar.json", "w", encoding="utf-8").write(raw)
open("assets/data/stories_ar.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print(len(chapters), "chapters;", sum(len(c["blocks"]) for c in chapters), "blocks")
for c in chapters: print(c["id"], c["titleEn"][:50], len(c["blocks"]))
