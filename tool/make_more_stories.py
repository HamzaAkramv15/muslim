#!/usr/bin/env python3
"""Builds two story books for the app from two English books on the Internet
Archive (rights not verified; owner accepted the risk on 2026-12-22):

 1. assets/data/caliphs_stories.json from "Biographies of the Rightly-Guided
    Caliphs" (Dar Al-Manarah, 2001; compiled from Ibn Katheer, At-Tabari,
    As-Suyooti and other historians): Abu Bakr, Umar, Uthman, Ali, and a fifth
    biography the book includes, Umar ibn Abdul-Azeez. The Internet Archive item
    en_Biographies_of_the_Rightly-Guided_Caliphs_islamdetailed.com has only OCR
    text (its *_djvu.txt file). Only OCR noise lines are removed (pure page numbers and lines of fewer
    than 3 letters); the rest is the OCR text unchanged, so it can hold
    recognition errors. The book's own outline of each biography is dropped.
 2. assets/data/women_stories.json from "Women Around the Messenger" by
    Muhammad Ali Qutub (English, Islamic Propagation Office in Rabwah, Riyadh,
    via islamweb.net). Born-digital PDF text, unchanged except that pure page-number
    lines are removed.

For both: lines are re-flowed into paragraphs and short unpunctuated lines are
marked as sub-headings (layout only); Quran verses and hadith are placed by
tool/story_enrich.py. A check proves the remaining words equal the source's.

Usage: CALIPHS_TXT=... WOMEN_PDF=... GUIDE_CACHE=... python3 tool/make_more_stories.py
"""
import hashlib, json, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
from story_enrich import enrich

TERM = tuple('.?!"\u201d)\u2019:;')
words = lambda t: re.findall(r"\S+", t)

def is_heading(s, prev_end):
    return (len(s) <= 70 and s and s[0].isupper() and not s.endswith(TERM + (",", "-"))
            and prev_end and sum(c.isalpha() for c in s) >= 3)

def reflow(seg, drop_numbers=True):
    """seg: list of (line, page_max_len). Returns (blocks, kept_lines)."""
    blocks, buf, prev_end, kept = [], [], True, []
    def flush():
        nonlocal buf
        if buf: blocks.append({"t": "p", "s": " ".join(buf)}); buf = []
    for l, mx in seg:
        s = l.strip()
        if not s: continue
        if drop_numbers and re.fullmatch(r"\d{1,4}", s): continue
        if sum(c.isalpha() for c in s) < 3 and not s.startswith(("(", "[", "{", "\u201c", '"')): continue
        kept.append(s)
        if is_heading(s, prev_end) and not buf:
            blocks.append({"t": "h", "s": s}); prev_end = True; continue
        if is_heading(s, True) and buf and buf[-1].endswith(TERM):
            flush(); blocks.append({"t": "h", "s": s}); prev_end = True; continue
        buf.append(s); prev_end = s.endswith(TERM)
        if len(l) < 0.8 * mx and prev_end: flush()
    flush()
    return blocks, kept

STOP = set("the of and to in a is he was his it that for with as be by on at an or not you i they we are were has have had this which from but all who him her their there when what said ibn abu bin al".split())
NOISE = []
DICT = set(w.strip().lower() for w in open('/usr/share/dict/words', encoding='utf-8', errors='ignore'))
def is_noise(s):
    """OCR reads Arabic script as Latin nonsense (e.g. 'VE: aby ag Fi Ba oT'). A line of
    4+ words with no English function word and 3+ short lower-case fragments is dropped."""
    tk = re.findall(r"[A-Za-z]+", s)
    if len(tk) < 4 or any(t.lower() in STOP for t in tk): return False
    long_ = [t.lower() for t in tk if len(t) >= 3]
    known = sum(1 for t in long_ if t in DICT)
    if not long_ or known / len(long_) >= 0.4: return False
    odd = any(re.search(r"[a-z][A-Z]", t) for t in tk) or len(re.findall(r"[^A-Za-z\s.,:;'\"-]", s)) >= 3
    return odd  # lower-case transliteration (a spelled-out dua) has none of these and is kept

def reflow_blank(seg):
    """For the OCR text, where a blank line separates paragraphs: blocks are the runs of
    non-blank lines. A block that starts in lower case after a block that has no final
    stop continues it (page breaks). A short block with no final stop is a heading."""
    groups, cur, kept = [], [], []
    for l, _ in seg:
        s = l.strip()
        if s and is_noise(s):
            NOISE.append(s); continue
        if not s:
            if cur: groups.append(cur); cur = []
            continue
        if re.fullmatch(r"\d{1,4}", s) or (sum(c.isalpha() for c in s) < 3 and not s.startswith(("(", "[", '"', "\u201c"))):
            continue
        cur.append(s); kept.append(s)
    if cur: groups.append(cur)
    blocks = []
    for g in groups:
        t = " ".join(g)
        if blocks and blocks[-1]["t"] == "p" and not blocks[-1]["s"].endswith(TERM) and t[0].islower():
            blocks[-1]["s"] += " " + t; continue
        head = (len(t) <= 80 and len(t.split()) <= 12 and t[0].isupper()
                and (t.endswith(":") or not t.endswith(TERM))
                and not re.search(r"\b(narrat|report|said|says|stated|relate|quote|recount)", t, re.I))
        blocks.append({"t": "h" if head else "p", "s": t})
    return blocks, kept

def load(pdf):
    raw = subprocess.run(["pdftotext", pdf, "-"], capture_output=True, text=True, check=True).stdout
    lines = []
    for p in raw.split("\f"):
        ls = p.split("\n")
        mx = max([len(l) for l in ls if l.strip()] or [0])
        lines += [(l.rstrip(), mx) for l in ls]
    return lines, hashlib.sha256(open(pdf, "rb").read()).hexdigest(), raw.count("\f")

def write(name, book, chapters):
    txt = json.dumps({"book": book, "chapters": chapters}, ensure_ascii=False, separators=(",", ":"))
    open(f"assets/data/{name}.json", "w", encoding="utf-8").write(txt)
    open(f"assets/data/{name}.sha256", "w").write(hashlib.sha256(txt.encode()).hexdigest())
    print(name, len(chapters), "chapters", len(txt) // 1024, "KB")

# ----------------------------------------------------------------- caliphs
raw = open(os.environ["CALIPHS_TXT"], encoding="utf-8", errors="strict").read()
sha = hashlib.sha256(raw.encode()).hexdigest()
_ls = raw.split("\n")
_mx = sorted(len(l) for l in _ls if l.strip())[int(len([1 for l in _ls if l.strip()]) * 0.9)]
lines = [(l.rstrip(), _mx) for l in _ls]
pages = raw.count("\f")
txt = [l for l, _ in lines]
# the five biography titles: a short line directly followed by "may Allah be pleased with him"
tl = [i for i, l in enumerate(txt)
      if l.strip().startswith(("may Allah be pleased with him", "(may Allah be pleased with him)")) and len(l.strip()) < 40
      and len(next((txt[j].strip() for j in range(i - 1, i - 5, -1) if txt[j].strip()), "")) < 40
      and not next((txt[j].strip() for j in range(i - 1, i - 5, -1) if txt[j].strip()), "").endswith((",", "."))]
tl = [i for i in tl if 400 < i < 16500]
assert len(tl) == 5, tl
nm = [next(txt[j].strip() for j in range(i - 1, i - 5, -1) if txt[j].strip()) for i in tl]
assert "Bakr" in nm[0] and "Khattaab" in nm[1] and "Affaan" in nm[2] and "Taalib" in nm[3] and "Azeez" in nm[4], nm
a, u, t, al, u2 = [next(j for j in range(i - 1, i - 5, -1) if txt[j].strip()) for i in tl]
end = next(i for i in range(u2 + 100, len(txt)) if txt[i].strip() == "References")
spec = [("abubakr", "Abu Bakr as-Siddiq", a, u), ("umar", "Umar ibn al-Khattab", u, t),
        ("uthman", "Uthman ibn Affan", t, al), ("ali", "Ali ibn Abi Talib", al, u2),
        ("umar2", "Umar ibn Abdul-Aziz (a later caliph)", u2, end)]
chapters, n_ref, n_h, outline_dropped = [], 0, 0, 0
for cid, ttl, s0, s1 in spec:
    seg = lines[next(j for j in range(s0 + 1, s0 + 8) if txt[j].strip().startswith(('may Allah', '(may Allah'))) + 1: s1]                      # after the name and "may Allah be pleased with him"
    seg = [(l, mx) for l, mx in seg]
    # drop the book's own outline: the run of short unpunctuated lines that follows the epigraph
    # (from the first 'Name and Lineage' / 'His Early Days' line until the body's 'Name and Lineage:' line)
    idx = [k for k, (l, _) in enumerate(seg) if re.match(r"^(Name and Lineage|His Early Days)\s*$", l.strip())]
    body = [k for k, (l, _) in enumerate(seg) if re.match(r"^(Name and Lineage|His Early Days):?\s*$", l.strip()) and l.strip().endswith(":")]
    if idx and body and body[0] > idx[0]:
        outline_dropped += body[0] - idx[0]; seg = seg[:idx[0]] + seg[body[0]:]
    blocks, kept = reflow_blank(seg)
    assert words(" ".join(kept)) == [w for b in blocks for w in words(b["s"])], cid
    chapters.append({"id": cid, "titleEn": ttl, "prophetId": cid if cid in ("abubakr", "umar", "uthman", "ali") else None,
                     "blocks": blocks})
r, h = enrich(chapters, None)
write("caliphs_stories", {"title": "Biographies of the Rightly-Guided Caliphs",
      "author": "Dar Al-Manarah; compiled from Ibn Katheer, At-Tabari, As-Suyooti and other historians",
      "edition": "English translation, first edition 2001, Dar Al-Manarah for Translation, Publishing and Distribution (Mansoura); the Internet Archive's OCR text of the PDF, so it can contain recognition errors",
      "via": "https://archive.org/details/en_Biographies_of_the_Rightly-Guided_Caliphs_islamdetailed.com",
      "txtSha256": sha}, chapters)
print("caliphs: outline lines dropped", outline_dropped, "| noise lines dropped", len(NOISE))
open("/tmp/claude-1000/s/605699862986/scratchpad/noise.txt", "w").write("\n".join(NOISE))

# ------------------------------------------------------------------- women
lines, sha, pages = load(os.environ["WOMEN_PDF"])
txt = [l for l, _ in lines]
def q(l): return l.strip().replace("\u2019", "'").replace("`", "'")
# (id, title as the book's list gives it, group, regex for the chapter's own heading line;
#  searched in order, each after the previous start)
WOMEN = [
 ("aaminah", "Aaminah bint Wahb", "The Mothers", r"Aaminah bint Wahb$"),
 ("haleemah", "Haleemah As-Sa'diyah", "The Mothers", r"Haleemah As-Sa'diyah$"),
 ("barakah", "Barakah (Umm Ayman) and Faatimah bint Asad", "The Mothers", r"Barakah \[Umm Ayman\]$"),
 ("khadeejah", "Khadeejah bint Khuwaylid", "The Prophet's Wives", r"Khadeejah bint Khuwaylid"),
 ("sawdahaisha", "Sawdah bint Zam'ah and Aisha bint Abu Bakr", "The Prophet's Wives", r"Sawdah and 'Aa'ishah, may Allah be pleased with them$"),
 ("maymoonah", "Maymoonah bint Al-Haarith", "The Prophet's Wives", r"Maymoonah, may"),
 ("hafsah", "Hafsah bint Umar", "The Prophet's Wives", r"Hafsah, may Allaah be pleased with her, Mother of the"),
 ("zaynabkhuz", "Zaynab bint Khuzaymah", "The Prophet's Wives", r"Zaynab bint Khuzaymah"),
 ("safiyyah", "Safiyyah bint Huyay", "The Prophet's Wives", r"Safiyah bint Huyay ibn Akhtab"),
 ("zaynabjahsh", "Zaynab bint Jahsh", "The Prophet's Wives", r"Zaynab bint Jahsh"),
 ("ummhabeebah", "Umm Habeebah (Ramlah bint Abu Sufyan)", "The Prophet's Wives", r"Umm Habeebah: Ramlah"),
 ("ummsalamah", "Umm Salamah", "The Prophet's Wives", r"Umm Salamah, may Allaah be pleased with her,$"),
 ("mariyah", "Maariyah the Egyptian", "The Prophet's Wives", r"Maariyah, may Allaah be pleased with her, the Copt"),
 ("juwayriyah", "Juwayriyah bint Al-Haarith", "The Prophet's Wives", r"Juwayriyah bint Al-Haarith"),
 ("ummhani", "Umm Haani' and Nab'ah", "Women connected with the Messenger", r"Umm Haani' and Nab"),
 ("asmaaab", "Asmaa' bint Abu Bakr", "Women connected with the Messenger", r"Asmaa' bint Abu Bakr,?$"),
 ("safiyyahm", "Safiyyah bint Abdul-Muttalib", "Women connected with the Messenger", r"Safiyah bint 'Abdul-Muttalib"),
 ("ummfadl", "Umm Al-Fadl", "Women connected with the Messenger", r"Umm Al-Fadl,$"),
 ("asmaaumays", "Asmaa' bint Umays", "Women connected with the Messenger", r"Asmaa' bint 'Umays$"),
 ("ummmabad", "Umm Ma'bad", "Women connected with the Messenger", r"Umm Ma'bad$"),
 ("ummammarah", "Umm Ammaarah (Naseebah bint Ka'b)", "Women connected with the Messenger", r"Umm 'Ammaarah"),
 ("rufaydah", "Rufaydah Al-Aslamiyah", "Women connected with the Messenger", r"Rufaydah Al-Aslamiyah"),
 ("ummwaraqah", "Umm Waraqah the Martyr", "Women connected with the Messenger", r"Umm Waraqah the Martyr"),
 ("ummkulthoomuqbah", "Umm Kulthoom bint Uqbah", "Women connected with the Messenger", r"Umm Kulthoom bint 'Uqbah"),
 ("ummsulaym", "Umm Sulaym bint Milhaan", "Women connected with the Messenger", r"Umm Sulaym bint Milhaan"),
 ("ummharam", "Umm Haraam bint Milhaan", "Women connected with the Messenger", r"Umm Haraam bint Milhaan"),
 ("faatimahkhattab", "Faatimah bint Al-Khattaab", "Women connected with the Messenger", r"Faatimah bint Al-Khattaab"),
 ("ummmanee", "Umm Manee'", "Women connected with the Messenger", r"Umm Manee"),
 ("khansaa", "Al-Khansaa'", "Women connected with the Messenger", r"Al-Khansaa' belonged to the tribe"),
 ("shaymaa", "Ash-Shaymaa', the Prophet's foster sister", "Women connected with the Messenger", r"Shaymaa', The Prophet's Foster Sister"),
 ("zaynab", "Zaynab the Great", "The Prophet's Daughters", r"Zaynab the Great"),
 ("ruqayyah", "Ruqayyah", "The Prophet's Daughters", r"Ruqayyah, the Lady of"),
 ("ummkulthoomd", "Umm Kulthoom", "The Prophet's Daughters", r"Umm Kulthoom,$"),
 ("faatimah", "Faatimah Az-Zahraa'", "The Prophet's Daughters", r"Faatimah Az-Zahraa'"),
]
# the book prints each group's list of names before its first chapter; skip those list lines
list_ends = []
for k, l in enumerate(txt):
    if q(l) in ("THE MOTHERS", "[Mothers of the Faithful]", "with the life of the Messenger, sallallaahu 'alayhi wa", "Daughters") and k > 150:
        j = k + 1
        while txt[j].strip(): j += 1
        list_ends.append((k, j))
in_list = lambda k: any(a <= k <= b for a, b in list_ends)
starts, cur = [], 150
for cid, ttl, g, rx in WOMEN:
    for k in range(cur, len(txt)):
        if re.match(rx, q(txt[k])) and not in_list(k):
            starts.append((cid, ttl, g, k)); cur = k + 1; break
    else:
        print("NOT FOUND", cid)
end_k = next(k for k, l in enumerate(txt) if k > starts[-1][3] and l.strip() == "Final Note")
bounds = [st[3] for st in starts] + [end_k]
LINK = {"khadeejah": "khadija", "sawdahaisha": "aisha", "faatimah": "fatima", "hafsah": "hafsa",
        "ummsalamah": "ummsalama", "zaynabjahsh": "zaynabjahsh", "juwayriyah": "juwayriya",
        "maymoonah": "maymuna", "ummhabeebah": "ummhabiba", "ummsulaym": "ummsulaym"}
_ids = {p["id"] for p in json.load(open("assets/data/sahaba.json"))["people"]}
LINK = {k: v for k, v in LINK.items() if v in _ids}   # a chapter links only to a page that exists
chapters = []
for (cid, ttl, g, k), nxt in zip(starts, bounds[1:]):
    j = k + 1
    if cid != "khansaa" and cid != "shaymaa":
        while j < nxt and txt[j].strip(): j += 1          # skip the heading's own wrapped lines
        # the "May Allaah be pleased with her" line is part of the heading, not of the text
    seg = lines[j:nxt] if cid not in ("khansaa", "shaymaa") else lines[k + (0 if cid == "khansaa" else 1):nxt]
    blocks, kept = reflow(seg)
    assert words(" ".join(kept)) == [w for b in blocks for w in words(b["s"])], cid
    chapters.append({"id": cid, "titleEn": ttl, "group": g, "prophetId": LINK.get(cid), "blocks": blocks})
QREF = re.compile(r"\[\s*Quran\s*(\d{1,3})\s*:\s*(\d{1,3})(?:\s*[-\u2013]\s*(\d{1,3}))?\s*\]")
enrich(chapters, QREF)
write("women_stories", {"title": "Women Around the Messenger",
      "author": "Muhammad Ali Qutb (Muhammad `Ali Qutb)",
      "edition": "English, Islamic Propagation Office in Rabwah, Riyadh (2010 / 1431 AH), source www.islamweb.net; translator not named; footnote text of the book stays where the page put it",
      "via": "https://archive.org/details/en_Women_Around_The_Messenger",
      "pdfSha256": sha, "pdfPages": pages}, chapters)
