#!/usr/bin/env python3
"""Builds assets/data/sahaba.json: for each Companion, the hadith that name him
or her, from Bukhari books 61-64, Muslim books 32 and 44 and Tirmidhi book 49.

Two groups, decided only by which BOOK a hadith sits in (not by the builder):
  virtues   = Bukhari 61, 62, 63; Muslim 44 (Merits of the Companions);
              Tirmidhi 49 (Virtues)
  incidents = Bukhari 64 (Military Expeditions); Muslim 32 (Jihad and Expeditions)
A hadith is listed only if the person's name occurs in BOTH the English body
(after the narrator line) and the Arabic text. Hadith whose every grading is
Daif are dropped. Hadith are stored once and referenced by key.
Run: GUIDE_CACHE=... python3 tool/make_sahaba.py
"""
import hashlib, json, os, re, urllib.request

CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
M = json.load(open("assets/data/hadith_manifest.json"))
BK = {b["id"]: b for b in M["books"]}
MARKS = re.compile("[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u0640]")

def edition(book, lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-{book}.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(BK[book]["files"][lang]["url"], f)
    return {h["hadithnumber"]: h for h in json.load(open(f))["hadiths"]}

POOLS = [("bukhari", {61, 62, 63}, "virtues"), ("bukhari", {64}, "incidents"),
         ("muslim", {44}, "virtues"), ("muslim", {32}, "incidents"), ("tirmidhi", {49}, "virtues")]

# id, English, Arabic, English regex (body), Arabic regex (marks removed)
P = [
 ("abubakr", "Abu Bakr as-Siddiq", "أبو بكر الصديق", r"Abu Bakr", r"أبو بكر|ابو بكر"),
 ("umar", "Umar ibn al-Khattab", "عمر بن الخطاب", r"(?<![Bb]in )(?<![Ii]bn )(?<!bin `)\b`?Umar\b", r"(?<!بن )(?<!ابن )\bعمر\b"),
 ("uthman", "Uthman ibn Affan", "عثمان بن عفان", r"\b`?Uthman\b", r"\bعثمان\b"),
 ("ali", "Ali ibn Abi Talib", "علي بن أبي طالب", r"\b`?Ali\b(?! bin Abi Talib's father)", r"\bعلي\b"),
 ("talha", "Talha ibn Ubaydillah", "طلحة بن عبيد الله", r"\bTalha\b", r"\bطلحة\b"),
 ("zubair", "Az-Zubair ibn al-Awwam", "الزبير بن العوام", r"\b(Az-)?Zubair\b", r"\bالزبير\b|\bزبير\b"),
 ("saad", "Sa'd ibn Abi Waqqas", "سعد بن أبي وقاص", r"Sa`?d bin Abi Waqqas|Sa'd bin Abi Waqqas", r"سعد بن أبي وقاص|سعد بن ابي وقاص|سعد بن مالك"),
 ("abdurrahman", "Abdur-Rahman ibn Awf", "عبد الرحمن بن عوف", r"Abdur[- ]Rahman bin `?Auf|`Abdur-Rahman bin `Auf", r"عبد الرحمن بن عوف"),
 ("abuubaida", "Abu Ubaidah ibn al-Jarrah", "أبو عبيدة بن الجراح", r"Abu `?Ubaida", r"أبو عبيدة|ابو عبيدة"),
 ("hasan", "Al-Hasan ibn Ali", "الحسن بن علي", r"\bAl-Hasan\b|\bHasan\b", r"\bالحسن\b"),
 ("husain", "Al-Husain ibn Ali", "الحسين بن علي", r"\bAl-Husain\b|\bHusain\b", r"\bالحسين\b"),
 ("bilal", "Bilal ibn Rabah", "بلال بن رباح", r"\bBilal\b", r"\bبلال\b"),
 ("khadija", "Khadija bint Khuwaylid", "خديجة بنت خويلد", r"\bKhadija\b", r"\bخديجة\b"),
 ("aisha", "Aisha bint Abi Bakr", "عائشة بنت أبي بكر", r"\b`?Aisha\b", r"\bعائشة\b"),
 ("fatima", "Fatima bint Muhammad", "فاطمة بنت محمد", r"\bFatima\b", r"\bفاطمة\b"),
 ("hafsa", "Hafsa bint Umar", "حفصة بنت عمر", r"\bHafsa\b", r"\bحفصة\b"),
 ("ummsalama", "Umm Salama (Hind bint Abi Umayya)", "أم سلمة", r"\bUmm Salama\b", r"أم سلمة|ام سلمة"),
 ("zaynabjahsh", "Zaynab bint Jahsh", "زينب بنت جحش", r"Zainab bint Jahsh", r"زينب بنت جحش"),
 ("sawda", "Sawda bint Zam'a", "سودة بنت زمعة", r"\bSauda\b", r"\bسودة\b"),
 ("juwayriya", "Juwayriya bint al-Harith", "جويرية بنت الحارث", r"\bJuwairiya\b", r"\bجويرية\b"),
 ("maymuna", "Maymuna bint al-Harith", "ميمونة بنت الحارث", r"\bMaimuna\b", r"\bميمونة\b"),
 ("ummhabiba", "Umm Habiba (Ramla bint Abi Sufyan)", "أم حبيبة", r"\bUmm Habiba\b", r"أم حبيبة|ام حبيبة"),
 ("asmaa", "Asma' bint Abi Bakr", "أسماء بنت أبي بكر", r"Asma'? bint Abi Bakr", r"أسماء بنت أبي بكر"),
 ("ummsulaym", "Umm Sulaym bint Milhan", "أم سليم", r"\bUmm Sulaim\b", r"أم سليم|ام سليم"),
 ("hamza", "Hamza ibn Abd al-Muttalib", "حمزة بن عبد المطلب", r"\bHamza\b", r"\bحمزة\b"),
 ("jafar", "Ja'far ibn Abi Talib", "جعفر بن أبي طالب", r"\bJa`?far\b", r"\bجعفر\b"),
 ("khalid", "Khalid ibn al-Walid", "خالد بن الوليد", r"Khalid bin Al-Walid|Khalid bin al-Walid", r"خالد بن الوليد"),
 ("salman", "Salman al-Farisi", "سلمان الفارسي", r"\bSalman\b", r"\bسلمان\b"),
 ("abudharr", "Abu Dharr al-Ghifari", "أبو ذر الغفاري", r"Abu Dhar\b", r"أبو ذر|ابو ذر"),
 ("muadh", "Mu'adh ibn Jabal", "معاذ بن جبل", r"Mu`?adh bin Jabal", r"معاذ بن جبل"),
 ("ibnmasud", "Abdullah ibn Mas'ud", "عبد الله بن مسعود", r"Ibn Mas`?ud|`Abdullah bin Mas`?ud", r"ابن مسعود|عبد الله بن مسعود"),
 ("ibnabbas", "Abdullah ibn Abbas", "عبد الله بن عباس", r"Ibn `?Abbas", r"ابن عباس"),
 ("saadmuadh", "Sa'd ibn Mu'adh", "سعد بن معاذ", r"Sa`?d bin Mu`?adh", r"سعد بن معاذ"),
 ("zaid", "Zaid ibn Haritha", "زيد بن حارثة", r"Zaid bin Haritha", r"زيد بن حارثة"),
 ("usama", "Usama ibn Zaid", "أسامة بن زيد", r"Usama\b", r"أسامة|اسامة"),
 ("ammar", "Ammar ibn Yasir", "عمار بن ياسر", r"\b`?Ammar\b", r"\bعمار\b"),
 ("ubayy", "Ubayy ibn Ka'b", "أبي بن كعب", r"Ubai bin Ka`?b|Ubayy bin Ka`?b", r"أبي بن كعب|ابي بن كعب"),
 ("zaidthabit", "Zaid ibn Thabit", "زيد بن ثابت", r"Zaid bin Thabit", r"زيد بن ثابت"),
 ("abdullahumar", "Abdullah ibn Umar", "عبد الله بن عمر", r"Ibn `?Umar|`Abdullah bin `Umar", r"ابن عمر|عبد الله بن عمر"),
 ("anas", "Anas ibn Malik", "أنس بن مالك", r"Anas bin Malik", r"أنس بن مالك|انس بن مالك"),
 ("abuhuraira", "Abu Hurairah", "أبو هريرة", r"Abu Huraira", r"أبو هريرة|ابو هريرة"),
 ("mus_ab", "Mus'ab ibn Umair", "مصعب بن عمير", r"Mus`?ab bin `?Umair", r"مصعب بن عمير"),
 ("abutalha", "Abu Talha al-Ansari", "أبو طلحة الأنصاري", r"Abu Talha", r"أبو طلحة|ابو طلحة"),
 ("hudhaifa", "Hudhaifa ibn al-Yaman", "حذيفة بن اليمان", r"Hudhaifa", r"حذيفة"),
 ("suhaib", "Suhaib ar-Rumi", "صهيب الرومي", r"Suhaib", r"صهيب"),
 ("saadubada", "Sa'd ibn Ubada", "سعد بن عبادة", r"Sa`?d bin `?Ubada", r"سعد بن عبادة"),
 ("uthmanmazun", "Uthman ibn Maz'un", "عثمان بن مظعون", r"`?Uthman bin Maz`?un", r"عثمان بن مظعون"),
]
fold = lambda s: MARKS.sub("", s)
body = lambda t: t.split(":", 1)[-1] if t.startswith(("Narrated", "(Narrated")) else t
hadith, people = {}, []
for pid, en_name, ar_name, ere, are in P:
    ere_c, are_c = re.compile(ere), re.compile(are)
    out = {"virtues": [], "incidents": []}
    for bk, secs, grp in POOLS:
        en, ar = edition(bk, "eng"), edition(bk, "ara")
        for n, h in sorted(en.items()):
            if h["reference"]["book"] not in secs: continue
            a = ar.get(n)
            if not a or not ere_c.search(body(h["text"])) or not are_c.search(fold(a["text"])): continue
            grades = [{"by": g["name"], "grade": g["grade"]} for g in (h.get("grades") or a.get("grades") or [])]
            if grades and all(g["grade"] == "Daif" for g in grades): continue
            key = f"{bk}:{n}"
            if key not in hadith:
                hadith[key] = {"book": bk, "bookName": BK[bk]["name"], "bookNameAr": BK[bk]["nameAr"], "n": n,
                               "inBook": h["reference"]["hadith"], "chapter": "", "ar": a["text"].strip(),
                               "en": h["text"].strip(), "grades": grades,
                               "claimEn": "", "claimAr": "", "showEn": "", "showAr": ""}
            out[grp].append(key)
    people.append({"id": pid, "nameEn": en_name, "nameAr": ar_name, **out})
people = [p for p in people if p["virtues"] or p["incidents"]]
res = {"source": "hadith-api pinned commit " + M["commit"], "hadith": hadith, "people": people}
raw = json.dumps(res, ensure_ascii=False, separators=(",", ":"))
open("assets/data/sahaba.json", "w", encoding="utf-8").write(raw)
open("assets/data/sahaba.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print(len(people), "people,", len(hadith), "hadith,", len(raw) // 1024, "KB")
for p in people: print(p["id"], len(p["virtues"]), len(p["incidents"]))
