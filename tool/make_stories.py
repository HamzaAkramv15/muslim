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

REF = re.compile(r"\(\s*(?:Ch(?:apter|\.)?|Surah|Sura|Qur'?an|Quran)[^()]{0,25}?(\d+)\s*[:.]\s*(\d+)(?:\s*[-\u2013]\s*(\d+))?[^()]{0,30}\)", re.I)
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
