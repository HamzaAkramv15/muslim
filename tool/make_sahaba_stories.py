#!/usr/bin/env python3
"""Builds assets/data/sahaba_stories.json from ONE book: "Men Around the
Messenger" by Khalid Muhammad Khalid (English translation, 60 Companions), from
the Internet Archive item men-around-the-messenger-saw.

Rights: the PDF's own first page says the book is copyright-free and may be
distributed provided its text is not altered; that notice is the compiler's
(gawaher.com), not confirmed by the rights holder, and the owner accepted the
risk on 2026-12-22 (registry: khalid-men-around-the-messenger).

The words are the PDF's text layer, unchanged. The script cuts the book at its
"(N)" chapter markers, drops the page furniture ("Page N of 255", the
gawaher.com line and the running title), re-flows hard-wrapped lines into
paragraphs and marks short unpunctuated lines as sub-headings (layout only; a
check proves the words are identical). It then adds, after the paragraph that
cites them, the Quran verses the book cites as "(2:30)" and the hadith it quotes
(same rules as tool/make_stories.py).

Usage: SAHABA_PDF=/path/to.pdf GUIDE_CACHE=... python3 tool/make_sahaba_stories.py
"""
import hashlib, json, os, re, subprocess

PDF = os.environ["SAHABA_PDF"]
raw = subprocess.run(["pdftotext", PDF, "-"], capture_output=True, text=True, check=True).stdout
pdf_sha = hashlib.sha256(open(PDF, "rb").read()).hexdigest()

# chapter number -> id used by assets/data/sahaba.json (None: no hadith page)
LINK = {1: "mus_ab", 2: "salman", 3: "abudharr", 4: "bilal", 5: "abdullahumar", 6: "saad", 7: "suhaib",
        8: "muadh", 11: "hamza", 12: "ibnmasud", 13: "hudhaifa", 14: "ammar", 17: "abuubaida",
        18: "uthmanmazun", 19: "zaid", 20: "jafar", 22: "khalid", 27: "talha", 28: "zubair",
        31: "zaidthabit", 35: "abuhuraira", 40: "abdurrahman", 44: "ubayy", 45: "saadmuadh",
        46: "saadubada", 47: "usama", 55: "ibnabbas"}
# only link to a Companion page that exists (tool/make_sahaba.py must run first)
_have = {x["id"] for x in json.load(open("assets/data/sahaba.json"))["people"]}
LINK = {n: i for n, i in LINK.items() if i in _have}
FURNITURE = re.compile(r"^(More info and Downloads at gawaher\.com|Page \d+ of 255|Men Around The Messenger)$")

lines = []
for p in raw.split("\f"):
    ls = [l.rstrip() for l in p.split("\n")]
    mx = max([len(l) for l in ls if l.strip() and not FURNITURE.match(l.strip())] or [0])
    for l in ls: lines.append((l, mx))

def title(name):
    if name != name.upper(): return name.strip()
    out = []
    for tok in name.split():
        parts = []
        for sub in tok.split("-"):
            j = next((k for k, ch in enumerate(sub) if ch.isalpha()), None)
            parts.append(sub if j is None else sub[:j] + sub[j].upper() + sub[j + 1:].lower())
        out.append("-".join(parts))
    return " ".join(out)

marks = [(i, int(re.fullmatch(r"\((\d{1,2})\)", l.strip()).group(1))) for i, (l, _) in enumerate(lines)
         if re.fullmatch(r"\((\d{1,2})\)", l.strip())]
# keep the first occurrence of 1..60 in increasing order
seq, want = [], 1
for i, n in marks:
    if n == want: seq.append((i, n)); want += 1
assert [n for _, n in seq] == list(range(1, 61)), [n for _, n in seq]

def content_lines(a, b):
    return [(l, mx) for l, mx in lines[a:b] if l.strip() and not FURNITURE.match(l.strip())]

pre_start = next(i for i, (l, _) in enumerate(lines) if l.strip() == "THE LIGHT THEY FOLLOWED")
far_start = next(i for i, (l, _) in enumerate(lines) if l.strip() == "FAREWELL" and i > seq[-1][0])
gloss = next(i for i, (l, _) in enumerate(lines) if l.strip() == "GLOSSARY" and i > far_start)
specs = [("light", "The Light They Followed", pre_start + 1, seq[0][0], None)]
for k, (i, n) in enumerate(seq):
    end = seq[k + 1][0] if k + 1 < len(seq) else far_start
    body = content_lines(i + 1, end)
    name = body[0][0].strip()
    # the name can wrap onto a second line in capitals; keep the first line only
    specs.append((f"c{n}", title(name), i + 1, end, n))
specs.append(("farewell", "Farewell", far_start + 1, gloss, None))

TERM = tuple('.?!"\u201d)\u2019:;')
def is_heading(s, prev_end):
    return (len(s) <= 70 and s and s[0].isupper() and not s.endswith(TERM + (",",))
            and not s.endswith("-") and prev_end)

chapters, src_words = [], []
words = lambda t: re.findall(r"\S+", t)
for cid, ttl, a, b, n in specs:
    seg = content_lines(a, b)
    if n is not None: seg = seg[1:]          # the name line becomes the title
    src_words += words(" ".join(l for l, _ in seg))
    blocks, buf, prev_end = [], [], True
    def flush():
        global buf
        if buf: blocks.append({"t": "p", "s": " ".join(buf)}); buf = []
    for l, mx in seg:
        s = l.strip()
        if is_heading(s, prev_end) and not buf:
            blocks.append({"t": "h", "s": s}); prev_end = True; continue
        if is_heading(s, True) and buf and buf[-1].endswith(TERM):
            flush(); blocks.append({"t": "h", "s": s}); prev_end = True; continue
        buf.append(s); short = len(l) < 0.8 * mx; prev_end = s.endswith(TERM)
        if short and prev_end: flush()
    flush()
    chapters.append({"id": cid, "titleEn": ttl, "prophetId": LINK.get(n) if n else None, "blocks": blocks})
assert src_words == [w for c in chapters for b in c["blocks"] for w in words(b["s"])], "words changed"

# ---------------------------------------------------------------------------
# Enrichment 1: Quran verses the book itself cites, e.g. "(Ch 2:30-39 Quran)".
# The verse is placed right after the paragraph that cites it. Arabic is the
# bundled Tanzil text, English the bundled Saheeh International. A reference is
# dropped (and listed) if it is out of range or if the paragraph's quoted words
# share no word of 6+ letters with the verse's translation.
# Enrichment 2: hadith the book quotes. A hadith is attached only if one hadith
# of the six collections shares a long run of identical words with the quoted
# text and clearly beats every other (>= 2x), after the last paragraph of that
# passage. Paragraphs that cite a Quran verse are skipped (a hadith may merely
# quote the verse).
# ---------------------------------------------------------------------------
import collections
CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
BK = {b["id"]: b for b in MANIFEST["books"]}
import urllib.request
def edition(book, lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-{book}.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(BK[book]["files"][lang]["url"], f)
    return {h["hadithnumber"]: h for h in json.load(open(f))["hadiths"]}

def table(path):
    t = {}
    for l in open(path, encoding="utf-8").read().split("\n"):
        if l.count("|") >= 2 and l[0].isdigit():
            a, b, x = l.split("|", 2); t[(int(a), int(b))] = x
    return t
AR, EN = table("assets/data/quran-uthmani.txt"), table("assets/data/translations/en.sahih.txt")
BASMALA = "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ "
def ayah_ar(sv, ay):
    x = AR[(sv, ay)]
    return x[len(BASMALA):] if ay == 1 and sv not in (1, 9) and x.startswith(BASMALA) else x

REF = re.compile(r"\(\s*(\d{1,3})\s*:\s*(\d{1,3})(?:\s*[-\u2013]\s*(\d{1,3}))?\s*\)")
words6 = lambda t: set(w for w in re.findall(r"[a-z]{6,}", t.lower()))
dropped_refs, n_ref = [], 0
for c in chapters:
    for b in c["blocks"]:
        if b["t"] != "p": continue
        seen = set(); vs = []
        for m in REF.finditer(b["s"]):
            sv, a1 = int(m.group(1)), int(m.group(2)); a2 = int(m.group(3) or a1)
            if (sv, a1, a2) in seen: continue
            seen.add((sv, a1, a2))
            if not (1 <= sv <= 114) or a2 < a1 or any((sv, k) not in AR for k in range(a1, a2 + 1)):
                dropped_refs.append((c["id"], m.group(0), "out of range")); continue
            en = [EN[(sv, k)] for k in range(a1, a2 + 1)]
            if not (words6(b["s"]) & words6(" ".join(en))):
                dropped_refs.append((c["id"], m.group(0), "no shared word")); continue
            vs.append({"s": sv, "from": a1, "to": a2,
                       "ar": [ayah_ar(sv, k) for k in range(a1, a2 + 1)], "en": en})
        if vs: b["q"] = vs; n_ref += len(vs)

K = 8
def norm(t):
    t = re.sub(r"\([^)]*\)|\[[^\]]*\]", "", t).replace("\u2019", "'")
    return re.findall(r"[a-z0-9']+", t.lower())
corpus = {}
for bk in ("bukhari", "muslim", "abudawud", "tirmidhi", "nasai", "ibnmajah"):
    for n, h in edition(bk, "eng").items():
        t = h["text"]; corpus[(bk, n)] = norm(t.split(":", 1)[-1] if t.startswith("Narrated") else t)
index = collections.defaultdict(set)
for k, w in corpus.items():
    for i in range(len(w) - K + 1): index[tuple(w[i:i + K])].add(k)
QUOTE = re.compile(r"[\"\u201c]([^\"\u201d]{40,}?)[\"\u201d]")
n_h = 0; hadith_log = []
for c in chapters:
    found = collections.defaultdict(list)       # key -> block indices
    for bi, b in enumerate(c["blocks"]):
        if b["t"] != "p" or "q" in b or REF.search(b["s"]): continue
        votes = collections.Counter()
        for q in QUOTE.findall(b["s"]):
            w = norm(q)
            for i in range(len(w) - K + 1):
                for k in index.get(tuple(w[i:i + K]), ()): votes[k] += 1
        top = votes.most_common(2)
        if top and top[0][1] >= 10 and (len(top) == 1 or top[0][1] >= 2 * top[1][1]):
            found[top[0][0]].append(bi)
    for key, idxs in found.items():
        groups, cur = [], [idxs[0]]
        for i in idxs[1:]:
            if i - cur[-1] <= 6: cur.append(i)
            else: groups.append(cur); cur = [i]
        groups.append(cur)
        bk, n = key
        e, a = edition(bk, "eng")[n], edition(bk, "ara").get(n)
        if not a: continue
        grades = [{"by": g["name"], "grade": g["grade"]} for g in (e.get("grades") or a.get("grades") or [])]
        if grades and all(g["grade"] == "Daif" for g in grades): continue
        h = {"book": bk, "bookName": BK[bk]["name"], "bookNameAr": BK[bk]["nameAr"], "n": n,
             "inBook": e["reference"]["hadith"], "chapter": "", "ar": a["text"].strip(), "en": e["text"].strip(),
             "grades": grades, "claimEn": "A hadith the book quotes here (matched by its exact wording).",
             "claimAr": "حديث يوردُه الكتاب هنا (طُوبق بلفظه).", "showEn": "", "showAr": ""}
        for g in groups:
            blk = c["blocks"][g[-1]]; blk.setdefault("h", []).append(h); n_h += 1
            hadith_log.append((c["id"], g[-1], bk, n))
print("quran refs placed:", n_ref, "dropped:", len(dropped_refs), dropped_refs[:12])
print("hadith placed:", n_h, hadith_log)

res = {"book": {"title": "Men Around the Messenger", "author": "Khalid Muhammad Khalid",
                "edition": "English translation; the translator is not named in the file; compiled by gawaher.com",
                "via": "https://archive.org/details/men-around-the-messenger-saw",
                "pdfSha256": pdf_sha, "pdfPages": raw.count("\f")},
       "chapters": chapters}
txt = json.dumps(res, ensure_ascii=False, separators=(",", ":"))
open("assets/data/sahaba_stories.json", "w", encoding="utf-8").write(txt)
open("assets/data/sahaba_stories.sha256", "w").write(hashlib.sha256(txt.encode()).hexdigest())
for c in chapters[:5] + chapters[-3:]:
    print(c["id"], c["titleEn"], len(c["blocks"]), sum(len(words(b["s"])) for b in c["blocks"]))
print(len(chapters), len(txt) // 1024, "KB")
