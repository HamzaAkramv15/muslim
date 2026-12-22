"""Shared by the story builders: places Quran verses and quoted hadith after the
paragraphs that cite them. See tool/make_sahaba_stories.py for the rules."""
import collections, json, os, re, urllib.request

def enrich(chapters, REF):
    """REF: compiled regex with groups (surah, ayah, ayah_to) or None to skip verses."""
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
    CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
    MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
    BK = {b["id"]: b for b in MANIFEST["books"]}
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

    words6 = lambda t: set(w for w in re.findall(r"[a-z]{6,}", t.lower()))
    dropped_refs, n_ref = [], 0
    for c in chapters:
        for b in c["blocks"]:
            if b["t"] != "p": continue
            seen = set(); vs = []
            for m in (REF.finditer(b["s"]) if REF else []):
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
            if b["t"] != "p" or "q" in b or (REF and REF.search(b["s"])): continue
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


    return n_ref, n_h
