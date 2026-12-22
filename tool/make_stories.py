#!/usr/bin/env python3
"""Builds assets/data/stories.json from ONE book: "Stories of the Prophets" by
Ibn Kathir, the English edition circulated by islambasics.com (translator not
stated in the file), taken from the Internet Archive item
stories-of-the-prophets-by-ibn-kathir-english-pdf.

NOT a verified-rights text: the owner accepted that risk on 2026-12-22 (see
docs/sources/registry.yaml, `ibn-kathir-stories-of-the-prophets`).

The words are the PDF's own text layer, unchanged. The script only (1) cuts the
book at its chapter headings, (2) drops the repeated footer line
"www.islambasics.com", and (3) re-flows hard-wrapped lines into paragraphs and
marks short unpunctuated lines as sub-headings. Layout only: a check at the end
proves that the words, in order, are identical to the PDF's.

Usage: STORIES_PDF=/path/to.pdf python3 tool/make_stories.py
"""
import hashlib, json, os, re, subprocess

PDF = os.environ["STORIES_PDF"]
raw = subprocess.run(["pdftotext", PDF, "-"], capture_output=True, text=True, check=True).stdout
pdf_sha = hashlib.sha256(open(PDF, "rb").read()).hexdigest()

# (id, title as in the book's contents, heading text in the body, prophets.json id or None)
CH = [
 ("adam", "Prophet Adam", "Prophet Adam", "adam"),
 ("idris", "Prophet Idris (Enoch)", "Prophet Idris (Enoch)", None),
 ("nuh", "Prophet Nuh (Noah)", "Prophet Nuh (Noah)", "nuh"),
 ("hud", "Prophet Hud", "Prophet Hud", None),
 ("salih", "Prophet Salih", "Prophet Salih", None),
 ("ibrahim", "Prophet Ibrahim (Abraham)", "Prophet Ibrahim (Abraham)", "ibrahim"),
 ("ismail", "Prophet Isma'il (Ishmael)", "Prophet Isma'il (Ishmael)", "ismail"),
 ("ishaq", "Prophet Ishaq (Isaac)", "Prophet Ishaq", None),
 ("yaqub", "Prophet Yaqub (Jacob)", "Prophet Yaqub (Jacob)", None),
 ("lut", "Prophet Lot", "Prophet Lot (Lut)", "lut"),
 ("shuaib", "Prophet Shuaib", "Prophet Shu\u2019aib", None),
 ("yusuf", "Prophet Yusuf (Joseph)", "Prophet Yusuf (Joseph)", "yusuf"),
 ("ayyub", "Prophet Ayoub (Job)", "Prophet Job (Ayoub)", "ayyub"),
 ("dhulkifl", "Prophet Dhul-Kifl", "Prophet Dhul - Kifl", None),
 ("yunus", "Prophet Yunus (Jonah)", "Prophet Yunus (Jonah)", "yunus"),
 ("musa", "Prophet Musa (Moses) and Harun (Aaron)", "Prophet Musa (Moses) and Harun (Aaron)", "musa"),
 ("hizqeel", "Prophet Hizqeel (Ezekiel)", "Prophet Hizqeel (Ezekiel)", None),
 ("elyas", "Prophet Elyas (Elisha)", "Prophet Elisha (Elyas)", None),
 ("shammil", "Prophet Shammil (Samuel)", "Prophet Shammil (Samuel)", None),
 ("dawud", "Prophet Dawud (David)", "Prophet Dawud (David)", "dawud"),
 ("sulaiman", "Prophet Sulaiman (Solomon)", "Prophet Sulaiman (Solomon)", "sulaiman"),
 ("shia", "Prophet Shia (Isaiah)", "Prophet Shia (Isaiah)", None),
 ("aramaya", "Prophet Aramaya (Jeremiah)", "Prophet Aramaya (Jeremiah)", None),
 ("daniel", "Prophet Daniel", "Prophet Daniel", None),
 ("uzair", "Prophet Uzair (Ezra)", "Prophet Uzair (Ezra)", None),
 ("zakariyah", "Prophet Zakariyah (Zechariah)", "Prophet Zakariyah (Zechariah)", None),
 ("yahya", "Prophet Yahya (John)", "Prophet Yahya (John)", None),
 ("isa", "Prophet Isa (Jesus)", "Prophet Isa", "isa"),
 ("muhammad", "Prophet Muhammad", "Prophet Muhammad", None),
]

pages = raw.split("\f")
lines = []                       # (text, page_max_len)
for p in pages:
    ls = [l.rstrip() for l in p.split("\n")]
    mx = max([len(l) for l in ls if l.strip()] or [0])
    for l in ls:
        lines.append((l, mx))

# locate each heading: first exact match after the contents block (line index > 32)
starts, cursor = [], 32
for cid, title, head, _ in CH:
    for i in range(cursor, len(lines)):
        if lines[i][0].strip() == head:
            starts.append(i); cursor = i + 1; break
    else:
        raise SystemExit(f"heading not found: {head!r}")
starts.append(len(lines))

TERM = tuple('.?!"\u201d)\u2019:;')
def is_heading(s, prev_end):
    return (len(s) <= 70 and s and s[0].isupper() and not s.endswith(TERM + (",",))
            and not s.endswith("-") and prev_end)

chapters = []
for k, (cid, title, head, pid) in enumerate(CH):
    seg = lines[starts[k] + 1: starts[k + 1]]
    seg = [(l, mx) for l, mx in seg if l.strip() and l.strip() != "www.islambasics.com"]
    blocks, buf, prev_end = [], [], True
    prev_short = True
    def flush():
        global buf
        if buf: blocks.append({"t": "p", "s": " ".join(buf)}); buf = []
    for l, mx in seg:
        s = l.strip()
        if is_heading(s, prev_end) and not buf:
            blocks.append({"t": "h", "s": s}); prev_end = True; continue
        if is_heading(s, True) and buf and buf[-1].endswith(TERM):
            flush(); blocks.append({"t": "h", "s": s}); prev_end = True; continue
        buf.append(s)
        short = len(l) < 0.8 * mx
        prev_end = s.endswith(TERM)
        if short and prev_end: flush()
    flush()
    chapters.append({"id": cid, "titleEn": title.replace("Prophet ", "", 1) if False else title,
                     "prophetId": pid, "blocks": blocks})

# Proof that only layout changed: words in order equal the PDF's, minus the footer.
def words(t): return re.findall(r"\S+", t)
src = []
for k in range(len(CH)):
    src += words(" ".join(l for l, _ in lines[starts[k] + 1: starts[k + 1]] if l.strip() != "www.islambasics.com"))
out_words = [w for c in chapters for b in c["blocks"] for w in words(b["s"])]
assert src == out_words, "words changed"

res = {"book": {"title": "Stories of the Prophets", "author": "Ibn Kathir (Al-Imam Ibn Kathir)",
                "edition": "English edition circulated by islambasics.com; translator not stated in the file",
                "via": "https://archive.org/details/stories-of-the-prophets-by-ibn-kathir-english-pdf",
                "pdfSha256": pdf_sha, "pdfPages": len(pages) - 1},
       "chapters": chapters}
txt = json.dumps(res, ensure_ascii=False, separators=(",", ":"))
open("assets/data/stories.json", "w", encoding="utf-8").write(txt)
open("assets/data/stories.sha256", "w").write(hashlib.sha256(txt.encode()).hexdigest())
for c in chapters:
    n = sum(len(words(b["s"])) for b in c["blocks"])
    print(c["id"], len(c["blocks"]), n)
print(len(txt))
