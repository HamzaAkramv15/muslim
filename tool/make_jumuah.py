#!/usr/bin/env python3
"""Builds assets/data/jumuah.json: what the sourced texts say about Friday.

Nothing is written from memory. Every item points to a hadith number in the
pinned hadith-api editions (assets/data/hadith_manifest.json); the script
loads it and checks that its English text contains the phrase listed, so a
wrong number fails the build. Arabic, English, book, number and gradings are
copied as the dataset has them. Titles and one-line statements are the
builder's (unreviewed). Quran 62:9-10 is copied unchanged from the pinned
Tanzil text and the bundled Saheeh International translation.
NOT included, on purpose: reciting Surah al-Kahf on Friday (no hadith that
says so was found in the six pinned collections; the Kahf hadith there are
about the Dajjal), the number of rak'ahs of Jumu'ah (not found), and any
ruling on who must attend (see docs/sources/research-notes.md, Round 12).
Run: GUIDE_CACHE=/some/dir python3 tool/make_jumuah.py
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

def item(book, n, phrase, claim_en, claim_ar):
    en = edition(book, "eng")[n]
    ar = edition(book, "ara").get(n)
    assert phrase.lower() in en["text"].lower(), f"{book} {n}: {phrase!r} not in {en['text'][:120]}"
    assert ar and ar["text"].strip(), f"{book} {n}: no Arabic text"
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or ar.get("grades") or [])]
    assert not grades or not all(g["grade"] == "Daif" for g in grades), f"{book} {n} is Daif in every grading"
    return {"book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": ar["text"].strip(), "en": en["text"].strip(), "grades": grades,
            "claimEn": claim_en, "claimAr": claim_ar, "showEn": "", "showAr": ""}

H = item
SECTIONS = [
 ("virtue", "The best day", "أفضل الأيام", [
   H("abudawud", 1046, "best day on which the sun has risen is Friday",
     "Friday is the best day on which the sun has risen; Adam was created on it.",
     "الجمعة خير يوم طلعت عليه الشمس، وفيها خُلق آدم."),
   H("muslim", 1976, "best day on which the sun has risen is Friday",
     "The same, in Sahih Muslim: Friday is the best day on which the sun has risen.",
     "وفي صحيح مسلم: خير يوم طلعت عليه الشمس يوم الجمعة.")]),
 ("prepare", "Getting ready", "الاستعداد", [
   H("bukhari", 877, "should take a bath",
     "Whoever attends the Friday prayer should take a bath.",
     "من حضر الجمعة فليغتسل."),
   H("bukhari", 883, "uses his (hair) oil or perfumes himself",
     "Bathing, purifying oneself, using oil or scent, going, not separating two people, praying what is written, and staying silent while the imam speaks.",
     "الاغتسال والتطهر والتطيب والذهاب وعدم التفريق بين اثنين والصلاة والإنصات للإمام."),
   H("abudawud", 347, "applies perfume",
     "Washing, perfume, good clothes, not stepping over people and no idle talk during the sermon.",
     "الاغتسال والطيب ولبس الحسن وعدم تخطي الرقاب وترك اللغو أثناء الخطبة.")]),
 ("early", "Going early", "التبكير", [
   H("bukhari", 881, "in the first hour",
     "Those who go in the first hour are like one who offered a camel, then a cow, a ram, a hen, and so on.",
     "من راح في الساعة الأولى فكأنما قرّب بدنة، ثم بقرة، ثم كبشًا، ثم دجاجة."),
   H("bukhari", 929, "angels stand at the gate of the mosque",
     "On Friday the angels stand at the gate of the mosque and write the names of those coming in order.",
     "تقف الملائكة يوم الجمعة على باب المسجد تكتب الأول فالأول.")]),
 ("khutbah", "The sermon", "الخطبة", [
   H("bukhari", 934, "keep quiet and listen",
     "While the imam is giving the sermon, even telling your companion to be quiet is idle speech.",
     "إذا قلت لصاحبك أنصت والإمام يخطب فقد لغوت."),
   H("muslim", 2021, "Have you offered two rak'ahs",
     "A man came in during the sermon; the Prophet ﷺ asked if he had prayed two rak'ahs and told him to pray them.",
     "جاء رجل والنبي ﷺ يخطب فسأله: أصليت ركعتين؟ فأمره أن يصلي.")]),
 ("hour", "The hour of acceptance", "ساعة الإجابة", [
   H("bukhari", 935, "There is an hour",
     "There is an hour on Friday in which a Muslim who asks Allah for something while praying is given it.",
     "في الجمعة ساعة لا يوافقها عبد مسلم قائم يصلي يسأل الله شيئًا إلا أعطاه."),
   H("tirmidhi", 491, "in it there is an hour",
     "On Friday there is an hour in which a worshipper standing in prayer who asks Allah is given it.",
     "فيه ساعة لا يوافقها مسلم قائم يصلي يسأل الله شيئًا إلا أعطاه.")]),
 ("salawat", "Blessings on the Prophet", "الصلاة على النبي ﷺ", [
   H("abudawud", 1531, "invoke many blessings on me on that day",
     "Among the best of your days is Friday, so invoke many blessings on the Prophet ﷺ on it.",
     "من أفضل أيامكم يوم الجمعة فأكثروا عليّ من الصلاة فيه.")]),
 ("fasting", "Fasting on Friday", "الصيام يوم الجمعة", [
   H("bukhari", 1985, "should fast on Friday unless he fasts a day before or after",
     "None of you should fast on Friday unless he fasts a day before it or after it.",
     "لا يصم أحدكم يوم الجمعة إلا أن يصوم قبله أو بعده.")]),
]

def line(path, key):
    for l in open(path, encoding="utf-8"):
        if l.startswith(key + "|"):
            return l.rstrip("\n").split("|", 2)[2]
    raise AssertionError(key)

verse = []
for a in (9, 10):
    ar = line("assets/data/quran-uthmani.txt", f"62|{a}")
    en = line("assets/data/translations/en.sahih.txt", f"62|{a}")
    verse.append({"ayah": a, "ar": ar, "en": en})
assert "ٱلْجُمُعَةِ" in verse[0]["ar"] and "Jumu" in verse[0]["en"]

out = {"source": "hadith-api pinned commit " + MANIFEST["commit"],
       "verse": {"surah": 62, "ayat": verse, "translation": "Saheeh International (bundled en.sahih)"},
       "sections": [{"id": i, "titleEn": te, "titleAr": ta, "hadith": rows} for i, te, ta, rows in SECTIONS]}
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/jumuah.json", "w", encoding="utf-8").write(raw)
open("assets/data/jumuah.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print({s["id"]: len(s["hadith"]) for s in out["sections"]})
