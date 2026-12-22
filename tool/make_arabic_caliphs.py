#!/usr/bin/env python3
"""Builds assets/data/caliphs_stories_ar.json (+ .sha256) from Al-Suyuti's
"Tarikh al-Khulafa'" on Shamela (shamela.ws/book/11995): the sections on Abu Bakr,
Umar, Uthman, Ali and Umar ibn Abd al-Aziz. The English book (Dar Al-Manarah,
compiled from Ibn Kathir, At-Tabari and As-Suyuti) draws on this work but is not
its translation, so the Arabic here is the source text for the same people, not a
line-for-line twin. Words are Shamela's own.

Env: SU_DIR = folder of saved pages <id>.html for shamela.ws/book/11995/<id>.
"""
import hashlib, html, json, os, re

D = os.environ["SU_DIR"]
RANGES = [("abubakr", "أبو بكر الصديق", 77, 186), ("umar", "عمر بن الخطاب", 186, 237),
          ("uthman", "عثمان بن عفان", 237, 260), ("ali", "علي بن أبي طالب", 260, 290),
          ("umar2", "عمر بن عبد العزيز", 351, 376)]


def page(n):
    s = open(f"{D}/{n}.html", encoding="utf-8").read()
    i = s.find('<div class="nass"'); j = s.find('<div id="appended_pages"', i)
    out = []
    for p in re.findall(r"<p>(.*?)</p>", s[i:j], re.S):
        p = re.sub(r'<a [^>]*class="btn_tag[^>]*>.*?</a>', "", p, flags=re.S)
        p = html.unescape(re.sub(r"<[^>]+>", "", p))
        p = re.sub(r"\s+", " ", p).strip()
        if p:
            out.append(p)
    return out


chapters = []
for cid, title, a, b in RANGES:
    blocks = []
    for n in range(a, b):
        for p in page(n):
            m = re.match(r"^\[\[(.+)\]\]$|^\[(.+)\]$", p)
            is_h = bool(m) and len(p) < 90
            blocks.append({"t": "h" if is_h else "p", "s": (m.group(1) or m.group(2)) if is_h else p})
    # the first block is the book's own title line for the chapter
    if blocks and blocks[0]["t"] == "p" and "هـ]" in blocks[0]["s"] and len(blocks[0]["s"]) < 90:
        blocks = blocks[1:]
    chapters.append({"id": cid, "titleEn": title, "prophetId": None, "blocks": blocks})

out = {"book": {"title": "تاريخ الخلفاء", "author": "جلال الدين السيوطي",
                "edition": "النص العربي من المكتبة الشاملة (دار المنهاج، جدة)، كتاب رقم 11995؛ الأقسام الخاصة بالخلفاء الأربعة وعمر بن عبد العزيز",
                "via": "https://shamela.ws/book/11995", "pdfSha256": "", "pdfPages": 0}, "chapters": chapters}
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/caliphs_stories_ar.json", "w", encoding="utf-8").write(raw)
open("assets/data/caliphs_stories_ar.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print([(c["id"], len(c["blocks"])) for c in chapters])
