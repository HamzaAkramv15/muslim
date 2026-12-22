#!/usr/bin/env python3
"""Builds assets/data/sahaba_stories_ar.json (+ .sha256): the Arabic text of
Khalid Muhammad Khalid's "Rijal Hawl al-Rasul" from Shamela (shamela.ws/book/9835),
cut into the same chapter ids (c1..c60) as the English book. Words are Shamela's own.

Env: KH_DIR = folder holding shamela.ws/book/9835/<id> pages saved as <id>.html
(ids 1..412), KH_TOC = the saved page https://shamela.ws/book/9835 (the index).
"""
import hashlib, html, json, os, re

D, TOC = os.environ["KH_DIR"], open(os.environ["KH_TOC"], encoding="utf-8").read()
toc = [(int(a), html.unescape(b)) for a, b in
       re.findall(r'href="https://shamela.ws/book/9835/(\d+)[^"]*"[^>]*>\s*([^<]+?)\s*<', TOC)]
assert len(toc) == 60, len(toc)
LAST = 412


def page(n):
    s = open(f"{D}/{n}.html", encoding="utf-8").read()
    i = s.find('<div class="nass"')
    j = s.find('<div id="appended_pages"', i)
    body = s[i:j]
    out = []
    for p in re.findall(r"<p>(.*?)</p>", body, re.S):
        p = re.sub(r'<a [^>]*class="btn_tag[^>]*>.*?</a>', "", p, flags=re.S)
        p = html.unescape(re.sub(r"<[^>]+>", "", p))
        p = re.sub(r"\s+", " ", p).strip()
        if p:
            out.append(p)
    return out


chapters = []
for k, (start, title) in enumerate(toc):
    end = toc[k + 1][0] if k + 1 < len(toc) else LAST + 1
    blocks = [{"t": "h", "s": title}]
    for n in range(start, end):
        for p in page(n):
            if p == title:
                continue
            blocks.append({"t": "p", "s": p})
    blocks = blocks[1:]  # the title is the chapter title
    chapters.append({"id": f"c{k + 1}", "titleEn": title, "prophetId": None, "blocks": blocks})

out = {"book": {
    "title": "رجال حول الرسول", "author": "خالد محمد خالد",
    "edition": "النص العربي من المكتبة الشاملة (دار الفكر، بيروت)، كتاب رقم 9835",
    "via": "https://shamela.ws/book/9835", "pdfSha256": "", "pdfPages": 0}, "chapters": chapters}
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/sahaba_stories_ar.json", "w", encoding="utf-8").write(raw)
open("assets/data/sahaba_stories_ar.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print(len(chapters), "chapters", sum(len(c["blocks"]) for c in chapters), "blocks")
