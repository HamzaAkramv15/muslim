#!/usr/bin/env python3
"""Builds assets/data/prayer_guides.json: for each prayer, hadith about its
sunnah prayers, what the Prophet (peace be upon him) recited, and reminders.

NOTHING here is written from memory. Each entry points to a hadith number in
the pinned hadith-api editions (assets/data/hadith_manifest.json); the script
loads that hadith, checks that its English text contains the phrase listed
for it (so a wrong number fails the build), and copies the Arabic, English,
book, number and the grading authorities exactly as the dataset has them.
Section titles are the builder's and are shown as unreviewed.
Run (needs the editions downloaded to GUIDE_CACHE, see below):
  python3 tool/make_prayer_guides.py
"""
import hashlib, json, os, urllib.request

CACHE = os.environ.get("GUIDE_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
BOOKS = {b["id"]: b for b in MANIFEST["books"]}

def edition(book, lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-{book}.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(BOOKS[book]["files"][lang]["url"], f)
    return {h["hadithnumber"]: h for h in json.load(open(f))["hadiths"]}

# Each entry: (book, number, phrase that must appear in the English text,
#              plain statement in English, plain statement in Arabic).
# The statement is the builder's one-line summary of exactly what that hadith
# says (unreviewed); the hadith itself is shown under it as the confirmation.
T12 = ("12 sunnah rak'ahs a day earn a house in Paradise: 4 before Dhuhr, 2 after Dhuhr, 2 after Maghrib, 2 after Isha and 2 before Fajr.",
       "من حافظ على ١٢ ركعة سنة في اليوم بنى الله له بيتًا في الجنة: ٤ قبل الظهر و٢ بعدها و٢ بعد المغرب و٢ بعد العشاء و٢ قبل الفجر.".replace("١٢","12").replace("٤","4").replace("٢","2"))
KAFIRUN = ("He recited Surat al-Kafirun (109) and Surat al-Ikhlas (112) in them.", "كان يقرأ فيهما سورة الكافرون وسورة الإخلاص.")
GUIDES = {
    "fajr": {
        "sunnah": [
            ("muslim", 1688, "better than this world", "2 rak'ahs before Fajr are better than this world and everything in it.", "ركعتا الفجر خير من الدنيا وما فيها."),
            ("bukhari", 592, "never missed two rak`at before the Fajr", "The Prophet \ufdfa never missed the 2 rak'ahs before Fajr.", "لم يكن النبي \ufdfa يترك ركعتين قبل صلاة الفجر."),
            ("tirmidhi", 414, "twelve Rak'ah", *T12),
        ],
        "recited": [
            ("muslim", 1690, "O unbelievers", "In the 2 rak'ahs before Fajr he recited Surat al-Kafirun (109) and Surat al-Ikhlas (112).", "كان يقرأ في ركعتي الفجر سورة الكافرون وسورة الإخلاص."),
            ("abudawud", 1256, "Say, O unbelievers", "Confirmed again: the same two surahs in the 2 rak'ahs before Fajr.", "وتأكيد آخر: السورتان نفسهما في ركعتي الفجر."),
            ("bukhari", 541, "60 to 100", "In the Fajr prayer itself he used to recite between 60 and 100 verses.", "كان يقرأ في صلاة الفجر ما بين ٦٠ إلى ١٠٠ آية.".replace("٦٠","60").replace("١٠٠","100")),
            ("muslim", 1027, "Qaf", "He used to recite Surat Qaf (50) in the morning prayer.", "كان يقرأ في صلاة الصبح بسورة ق."),
            ("bukhari", 891, "Tanzil", "In the Friday Fajr he recited Surat as-Sajdah (32) and Surat al-Insan (76).", "كان يقرأ في فجر الجمعة سورة السجدة وسورة الإنسان."),
        ],
        "reminder": [
            ("muslim", 1493, "protection of Allah", "Whoever prays the morning prayer is under Allah's protection.", "من صلى الصبح فهو في ذمة الله."),
            ("muslim", 1482, "most burdensome", "Fajr and Isha are the heaviest prayers for the hypocrites; their reward is so great that people would come even crawling.", "الفجر والعشاء أثقل الصلوات على المنافقين، ولو علموا ما فيهما لأتوهما ولو حبوًا."),
        ],
    },
    "dhuhr": {
        "sunnah": [
            ("abudawud", 1251, "four rak'ahs in my house", "He prayed 4 rak'ahs before Dhuhr, then led the prayer, then prayed 2 rak'ahs after it.", "كان يصلي قبل الظهر ٤ ركعات ثم يصلي بالناس ثم يصلي بعدها ركعتين.".replace("٤","4")),
            ("bukhari", 937, "before the Zuhr prayer and two rak`at after it", "He also prayed 2 rak'ahs before Dhuhr and 2 after it.", "وكان يصلي ركعتين قبل الظهر وركعتين بعدها."),
            ("muslim", 1694, "twelve rak'ahs", "12 rak'ahs a day earn a house in Paradise; Umm Habiba never left them after she heard it.", "من صلى ١٢ ركعة في اليوم والليلة بُني له بيت في الجنة، وما تركتهن أم حبيبة منذ سمعت ذلك.".replace("١٢","12")),
            ("tirmidhi", 414, "Four Rak'ah before Zuhr", *T12),
        ],
        "recited": [],
        "reminder": [],
    },
    "asr": {
        "sunnah": [
            ("tirmidhi", 429, "four Rak'ah before Al-Asr", "The Prophet \ufdfa prayed 4 rak'ahs before Asr.", "كان النبي \ufdfa يصلي قبل العصر ٤ ركعات.".replace("٤","4")),
            ("tirmidhi", 430, "four before Al-Asr", "May Allah have mercy on a man who prays 4 rak'ahs before Asr.", "رحم الله امرأً صلى قبل العصر ٤ ركعات.".replace("٤","4")),
        ],
        "recited": [],
        "reminder": [("bukhari", 552, "misses the `Asr prayer", "Missing the Asr prayer is like losing your family and your property.", "من فاتته صلاة العصر فكأنما وُتر أهله وماله.")],
    },
    "maghrib": {
        "sunnah": [
            ("bukhari", 937, "two rak`at after the Maghrib", "He prayed 2 rak'ahs after Maghrib, in his house.", "كان يصلي بعد المغرب ركعتين في بيته."),
            ("tirmidhi", 414, "Maghrib", *T12),
        ],
        "recited": [
            ("bukhari", 765, "at-Tur", "He recited Surat at-Tur (52) in the Maghrib prayer.", "كان يقرأ في صلاة المغرب بسورة الطور."),
            ("tirmidhi", 431, "Maghrib", "In the 2 rak'ahs after Maghrib he recited Surat al-Kafirun (109) and Surat al-Ikhlas (112).", "كان يقرأ في ركعتين بعد المغرب سورة الكافرون وسورة الإخلاص."),
        ],
        "reminder": [],
    },
    "isha": {
        "sunnah": [
            ("bukhari", 1172, "`Isha'", "He prayed 2 rak'ahs after Isha, in his house.", "كان يصلي بعد العشاء ركعتين في بيته."),
            ("tirmidhi", 414, "Isha", *T12),
            ("bukhari", 996, "witr", "He prayed Witr at different times of the night, from after Isha until the last hour.", "كان يوتر في أوقات مختلفة من الليل، من بعد العشاء إلى آخره."),
        ],
        "recited": [("bukhari", 7546, "Fig and the Olive", "He recited Surat at-Tin (95) in the Isha prayer, in a beautiful voice.", "كان يقرأ في العشاء بسورة التين بصوت حسن.")],
        "reminder": [
            ("muslim", 1445, "delayed", "He once delayed Isha until late in the night and said this is its proper time, were it not a burden on his people.", "أخّر العشاء مرة حتى مضى شطر من الليل وقال إنه لوقتها لولا أن أشق على أمتي."),
            ("muslim", 1482, "most burdensome", "Fajr and Isha are the heaviest prayers for the hypocrites; their reward is so great that people would come even crawling.", "الفجر والعشاء أثقل الصلوات على المنافقين، ولو علموا ما فيهما لأتوهما ولو حبوًا."),
        ],
    },
}
AFTER = [
    ("muslim", 1352, "thirty-three", "After every prayer: say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu Akbar 33 times, then complete 100 with La ilaha illa Allah wahdahu la sharika lah...", "بعد كل صلاة: سبحان الله ٣٣ مرة والحمد لله ٣٣ مرة والله أكبر ٣٣ مرة ثم تمام المئة: لا إله إلا الله وحده لا شريك له...".replace("٣٣","33")),
    ("tirmidhi", 3412, "thirty-four", "Another narration: SubhanAllah 33, Alhamdulillah 33 and Allahu Akbar 34 at the end of every prayer.", "وفي رواية: سبحان الله ٣٣ والحمد لله ٣٣ والله أكبر ٣٤ في دبر كل صلاة.".replace("٣٣","33").replace("٣٤","34")),
]

def item(book, n, phrase, claim_en, claim_ar):
    en = edition(book, "eng")[n]
    ar = edition(book, "ara").get(n)
    assert phrase.lower() in en["text"].lower(), f"{book} {n}: phrase {phrase!r} not in text: {en['text'][:120]}"
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or (ar or {}).get("grades") or [])]
    return {"book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": (ar["text"].strip() if ar else ""), "en": en["text"].strip(), "grades": grades,
            "claimEn": claim_en, "claimAr": claim_ar}

out = {"source": "hadith-api pinned commit " + MANIFEST["commit"], "prayers": {}}
for p, secs in GUIDES.items():
    out["prayers"][p] = {k: [item(*r) for r in v] for k, v in secs.items()}
    out["prayers"][p]["after"] = [item(*r) for r in AFTER]
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/prayer_guides.json", "w", encoding="utf-8").write(raw)
open("assets/data/prayer_guides.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print({p: {k: len(v) for k, v in s.items()} for p, s in out["prayers"].items()})
