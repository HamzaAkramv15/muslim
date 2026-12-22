#!/usr/bin/env python3
"""Builds assets/data/women_stories_ar.json (+ .sha256): the Arabic book "Nisa'
Hawl ar-Rasul" (Tarajim wa Qasas), Internet Archive item 20200429_20200429_0107,
cut into the same chapter ids as the English "Women Around the Messenger".
The scan was re-read with Tesseract 5 (ara, tessdata_best, 300 dpi; see
tool/ocr_women_page.sh), so the text is OCR: diacritics and some words can be
misread. Page headers, page numbers and lines that are mostly not Arabic letters
are dropped. Env: WOMEN_OCR = all pages joined with a form feed.
"""
import hashlib, json, os, re

PAGES = open(os.environ["WOMEN_OCR"], encoding="utf-8").read().split("\n\f")
# id: (Arabic title, first pdf page); a chapter runs to the next start (extras included)
CH = [
 ("aaminah", "آمنة بنت وهب", 12), ("haleemah", "حليمة السعدية", 16),
 ("barakah", "بركة (أم أيمن) وفاطمة بنت أسد", 21), ("khadeejah", "خديجة بنت خويلد (أم المؤمنين)", 36),
 ("sawdahaisha", "سودة بنت زمعة وعائشة بنت أبي بكر", 50), ("hafsah", "حفصة بنت عمر", 75),
 ("zaynabkhuz", "زينب بنت خزيمة (أم المساكين)", 85), ("ummsalamah", "أم سلمة (هند بنت أبي أمية)", 94),
 ("zaynabjahsh", "زينب بنت جحش", 108), ("juwayriyah", "جويرية بنت الحارث", 119),
 ("ummhabeebah", "رملة بنت أبي سفيان (أم حبيبة)", 130), ("safiyyah", "صفية بنت حيي", 140),
 ("maymoonah", "ميمونة بنت الحارث الهلالية", 150), ("mariyah", "مارية القبطية", 169),
 ("ummhani", "أم هانئ", 182), ("asmaaab", "أسماء بنت أبي بكر (ذات النطاقين)", 189),
 ("safiyyahm", "صفية بنت عبد المطلب", 193), ("ummfadl", "أم الفضل", 202),
 ("asmaaumays", "أسماء بنت عميس", 213), ("ummmabad", "أم معبد", 220),
 ("ummammarah", "أم عمارة (نسيبة بنت كعب)", 225), ("rufaydah", "رفيدة الأسلمية", 233),
 ("ummwaraqah", "أم ورقة الشهيدة", 235), ("ummkulthoomuqbah", "أم كلثوم بنت عقبة", 242),
 ("ummsulaym", "أم سليم بنت ملحان", 254), ("ummharam", "أم حرام بنت ملحان", 258),
 ("faatimahkhattab", "فاطمة بنت الخطاب", 266), ("ummmanee", "أم منيع (أسماء بنت عمرو)", 274),
 ("khansaa", "الخنساء", 280), ("shaymaa", "الشيماء", 292), ("zaynab", "زينب الكبرى", 392),
 ("ruqayyah", "رقية", 401), ("ummkulthoomd", "أم كلثوم", 410), ("faatimah", "فاطمة الزهراء", 419),
]
# chapters of the Arabic book that the English book does not have: only used as cut points
EXTRA = [11, 296, 306, 314, 322, 334, 344, 360, 370, 382, 441]
STARTS = sorted({c[2] for c in CH} | set(EXTRA))
HEADER = re.compile(r"^[\d٠-٩]*\s*.{0,6}(نساء|زوجات|أمهات|بنات|حفيدات)[^/|]{0,25}[/|]")
AR = re.compile(r"[\u0621-\u064A]")


FOOT = re.compile(r"^[\(\[]?\s*[\d٠-٩\*]+\s*[\)\]]")
# the printed salutation sign after the Prophet's name is read by OCR as "كلة" etc.
D = "[\u064B-\u0652]*"
SALAT = re.compile(r"(?<=\s)ك" + D + "(?:ل" + D + "[ةقل]|ي" + D + "[ةه]|ل" + D + "ي" + D + "[ةه])" + D + r"(?=[\s،.:؛])")


def lines_of(n):
    out = []
    raw = [l.strip() for l in PAGES[n - 1].split("\n")]
    cut = next((i for i, l in enumerate(raw) if i > 3 and FOOT.match(l)), len(raw))
    for i, ln in enumerate(raw[:cut]):
        if not ln or (i < 2 and HEADER.match(ln)):
            continue
        ln = re.sub(r"[\u200e\u200f\u202a-\u202e]", "", ln)
        body = re.sub(r"[\s\d٠-٩\W]", "", ln)
        if len(body) < 3 or len(AR.findall(ln)) < 0.7 * len(body):
            continue  # OCR noise
        toks = ln.split()
        good = [t for t in toks if len(AR.findall(t)) >= 3]
        if len(good) < 0.5 * len(toks):
            continue  # mostly footnote marks and OCR specks
        # drop tokens that are only digits/specks, and lone letters other than the conjunction
        keep = [t for t in toks if AR.search(t) and (len(AR.findall(t)) > 1 or t in ("و", "أ", "ا"))
                or re.fullmatch(r"[.،؛:؟!«»\"()\-]+", t)]
        out.append(SALAT.sub("ﷺ", " ".join(keep)))
    return out


chapters = []
for cid, title, a in CH:
    b = next(s for s in STARTS if s > a)
    blocks, cur = [], []
    for n in range(a, b):
        L = lines_of(n)
        if not L:
            continue
        med = sorted(len(x) for x in L)[len(L) // 2]
        for k, ln in enumerate(L):
            cur.append(ln)
            if len(ln) < 0.72 * med or ln.endswith(("؟", "!")):
                blocks.append({"t": "p", "s": " ".join(cur)}); cur = []
    if cur:
        blocks.append({"t": "p", "s": " ".join(cur)})
    while blocks and len(blocks[0]["s"]) < 28:  # the title lines of the chapter page
        blocks = blocks[1:]
    chapters.append({"id": cid, "titleEn": title, "prophetId": None, "blocks": blocks})

out = {"book": {"title": "نساء حول الرسول (تراجم وقصص)", "author": "غير مذكور في النص الممسوح",
                "edition": "نص عربي بالتعرف الضوئي على الحروف (OCR) من مسح للكتاب على أرشيف الإنترنت؛ قد تحوي بعض الكلمات والتشكيل أخطاء قراءة",
                "via": "https://archive.org/details/20200429_20200429_0107", "pdfSha256": "", "pdfPages": 465},
       "chapters": chapters}
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/women_stories_ar.json", "w", encoding="utf-8").write(raw)
open("assets/data/women_stories_ar.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print(len(chapters), sum(len(c["blocks"]) for c in chapters))
