#!/usr/bin/env python3
"""Builds assets/data/islamic_events.json: the events shown in the Hijri
calendar (Islamic New Year, Ashura, Ramadan nights, the two Eids, the days of
Hajj, white days, the sacred months and others).

Every event carries a `status` that the calendar shows next to it:
  hadith        a hadith in the pinned hadith-api editions names the event and
                gives its date (the script checks a phrase of the English text)
  hadith_event  a hadith names the event but the Hijri date comes from the
                calendar convention or from other sources not opened here
  none          observed by many Muslims; NO source was opened for it and
                scholars differ about it. The owner asked for these to be shown
                (2026-12-16); they are labelled so nobody mistakes them for a
                sourced date.
Hadith text, numbers and gradings are copied unchanged from the editions
(sha256-checked against assets/data/hadith_manifest.json). The one-line
summaries are the builder's and shown as unreviewed.
"""
import hashlib, json, os, re, sys, urllib.request

CACHE = os.environ.get("ADHKAR_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
BOOKS = {b["id"]: b for b in MANIFEST["books"]}
FASTING = {d["id"]: d for d in json.load(open("assets/data/fasting_days.json"))["days"]}

def edition(book, lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-{book}.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(BOOKS[book]["files"][lang]["url"], f)
    raw = open(f, "rb").read()
    assert hashlib.sha256(raw).hexdigest() == BOOKS[book]["files"][lang]["sha256"], f
    return {h["hadithnumber"]: h for h in json.loads(raw)["hadiths"]}

def hadith(book, n, phrase, claim_en, claim_ar):
    en = edition(book, "eng")[n]
    ar = edition(book, "ara").get(n)
    text = en["text"].strip()
    assert phrase.lower() in text.lower(), f"{book} {n}: {phrase!r} not in {text[:150]!r}"
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or (ar or {}).get("grades") or [])]
    return {"book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": (ar["text"].strip() if ar else ""), "en": text, "grades": grades,
            "claimEn": claim_en, "claimAr": claim_ar, "showEn": "", "showAr": "", "count": None}

def fasting(day_id, key="hadith"):
    return [dict(h) for h in FASTING[day_id][key]]

H = hadith
SACRED = H("bukhari", 4662, "four of which are sacred",
           "The year has twelve months, four of them sacred: Dhu al-Qi'dah, Dhu al-Hijjah, Muharram and Rajab.",
           "السنة اثنا عشر شهرًا منها أربعة حرم: ذو القعدة وذو الحجة والمحرم ورجب.")
WHITE = [H("abudawud", 2449, "thirteenth, fourteenth and fifteenth",
           "The Prophet ﷺ commanded fasting the white days: the 13th, 14th and 15th of the month.",
           "كان النبي ﷺ يأمر بصيام الأيام البيض: الثالث عشر والرابع عشر والخامس عشر."),
         H("tirmidhi", 761, "thirteenth, fourteenth, and fifteenth",
           "To Abu Dharr: when you fast three days of a month, fast the 13th, 14th and 15th.",
           "لأبي ذر: إذا صمت من الشهر ثلاثة أيام فصم الثالث عشر والرابع عشر والخامس عشر.")]
FITR = H("tirmidhi", 802, "Al-Fitr is the day",
         "Al-Fitr is the day people break the fast, and Al-Adha is the day people sacrifice.",
         "الفطر يوم يفطر الناس، والأضحى يوم يضحي الناس.")

# (id, titleEn, titleAr, month (0 = every month), days ([] = the whole month),
#  status, noteEn, noteAr, [hadith], kind)
# kind: day (a marked date), month (a banner), hajj (pilgrims' days)
EVENTS = [
 ("new_year", "Islamic New Year", "رأس السنة الهجرية", 1, [1], "none",
  "The first day of the Hijri year. No hadith was opened that assigns it an observance.",
  "أول يوم من السنة الهجرية. لم يُفتح حديث يجعل له شعيرة.", [], "day"),
 ("muharram", "Muharram, a sacred month", "المحرم، شهر حرام", 1, [], "hadith",
  "Muharram is one of the four sacred months.", "المحرم أحد الأشهر الحرم الأربعة.", [SACRED], "month"),
 ("tasua", "Tasu'a (9 Muharram)", "تاسوعاء (٩ محرم)", 1, [9], "hadith_event",
  "Ibn Abbas: count from the crescent of Muharram and fast on the ninth. His words, not the Prophet's ﷺ.",
  "ابن عباس: إذا رأيت هلال المحرم فاعدد وأصبح يوم التاسع صائمًا. هذا قوله لا قول النبي ﷺ.",
  [H("tirmidhi", 754, "ninth", "Ibn Abbas on which day to fast for Ashura: count, then fast on the ninth.",
     "ابن عباس في أي يوم يُصام عاشوراء: إذا رأيت هلال المحرم فاعدد وأصبح يوم التاسع صائمًا.")], "day"),
 ("ashura", "Day of Ashura (10 Muharram)", "يوم عاشوراء (١٠ محرم)", 1, [10], "hadith",
  "A fasting day named in the hadith; the date is given by a second hadith.",
  "يوم صيام ذكره الحديث، وتاريخه في حديث آخر.", fasting("ashura") + fasting("ashura", "dateSource"), "day"),
 ("rajab", "Rajab, a sacred month", "رجب، شهر حرام", 7, [], "hadith",
  "Rajab is one of the four sacred months.", "رجب أحد الأشهر الحرم الأربعة.", [SACRED], "month"),
 ("isra_miraj", "Isra and Mi'raj (27 Rajab)", "الإسراء والمعراج (٢٧ رجب)", 7, [27], "hadith_event",
  "A hadith tells of the night of the Ascent, but no hadith opened here gives its date. 27 Rajab is the customary date and scholars differ.",
  "يذكر الحديث ليلة المعراج ولا حديث مما فُتح هنا يحدد تاريخها. ٢٧ رجب هو التاريخ المشهور والعلماء مختلفون.",
  [H("bukhari", 3239, "night of my Ascent", "The Prophet ﷺ described what he saw on the night of his Ascent to the heaven.",
     "وصف النبي ﷺ ما رآه ليلة عُرج به إلى السماء.")], "day"),
 ("mawlid", "Mawlid (12 Rabi' al-awwal)", "المولد النبوي (١٢ ربيع الأول)", 3, [12], "none",
  "Observed by many Muslims; scholars differ on whether to observe it and on the date. No source was opened for it.",
  "يحييه كثير من المسلمين، والعلماء مختلفون في إحيائه وفي تاريخه. لم يُفتح له مصدر.", [], "day"),
 ("nisf_shaban", "Mid-Sha'ban (15 Sha'ban)", "ليلة النصف من شعبان (١٥ شعبان)", 8, [15], "none",
  "Observed by many Muslims; scholars differ about it. No source was opened for it.",
  "يحييها كثير من المسلمين، والعلماء مختلفون فيها. لم يُفتح لها مصدر.", [], "day"),
 ("last_ten", "The last ten nights of Ramadan", "العشر الأواخر من رمضان", 9, list(range(21, 31)), "hadith",
  "The Prophet ﷺ kept the nights awake in worship, and used to seclude himself in the mosque (i'tikaf).",
  "كان النبي ﷺ يحيي الليل ويعتكف في العشر الأواخر.",
  [H("abudawud", 1376, "last ten days of Ramadan", "When the last ten days of Ramadan came, the Prophet ﷺ kept vigil in prayer through the night.",
     "إذا دخل العشر الأواخر من رمضان أحيا النبي ﷺ الليل."),
   H("muslim", 2780, "last ten days of Ramadan", "The Prophet ﷺ used to observe i'tikaf in the last ten days of Ramadan.",
     "كان النبي ﷺ يعتكف في العشر الأواخر من رمضان.")], "day"),
 ("laylat_qadr", "Laylat al-Qadr, the night to seek", "ليلة القدر، تُلتمس في الوتر", 9, [21, 23, 25, 27, 29], "hadith",
  "Seek it in the odd nights of the last ten. Some hadith name the 27th. The night belongs to the evening before the marked day.",
  "تُلتمس في الليالي الوترية من العشر الأواخر، وفي بعض الأحاديث أنها ليلة سبع وعشرين. والليلة تسبق اليوم المعلَّم.",
  [H("abudawud", 1381, "twenty first", "Seek Laylat al-Qadr in the last ten nights, on the 21st, 23rd, 25th, 27th and 29th.",
     "التمسوا ليلة القدر في العشر الأواخر ليلة إحدى وعشرين وثلاث وعشرين وخمس وعشرين وسبع وعشرين وتسع وعشرين."),
   H("muslim", 1786, "twenty-seventh night", "Ubayy bin Ka'b: it is the twenty-seventh night.",
     "أبي بن كعب: هي ليلة سبع وعشرين.")], "day"),
 ("eid_fitr", "Eid al-Fitr (1 Shawwal)", "عيد الفطر (١ شوال)", 10, [1], "hadith_event",
  "Al-Fitr is the day people break the fast. The hadith names the day by what is done; 1 Shawwal follows from the end of Ramadan in the calendar. The day depends on moon sighting.",
  "الفطر يوم يفطر الناس. الحديث يسمي اليوم بما يُفعل فيه، وأول شوال يأتي بعد نهاية رمضان في التقويم. ويتبع اليوم رؤية الهلال.", [FITR], "day"),
 ("shawwal_six", "Six days of Shawwal", "ست من شوال", 10, [], "hadith",
  "Voluntary fasting after Ramadan.", "صيام تطوع بعد رمضان.", fasting("shawwal"), "month"),
 ("dhul_qidah", "Dhu al-Qi'dah, a sacred month", "ذو القعدة، شهر حرام", 11, [], "hadith",
  "Dhu al-Qi'dah is one of the four sacred months.", "ذو القعدة أحد الأشهر الحرم الأربعة.", [SACRED], "month"),
 ("dhul_hijjah", "Dhu al-Hijjah, a sacred month", "ذو الحجة، شهر حرام", 12, [], "hadith",
  "Dhu al-Hijjah is one of the four sacred months.", "ذو الحجة أحد الأشهر الحرم الأربعة.", [SACRED], "month"),
 ("first_ten", "The first ten days of Dhu al-Hijjah", "العشر الأوائل من ذي الحجة", 12, list(range(1, 11)), "hadith",
  "No good deeds on other days are better than those done in these days.",
  "ما العمل في أيام أفضل منه في هذه الأيام.",
  [H("bukhari", 969, "first ten days of Dhul Hijja", "No good deeds done on other days are superior to those done on these first ten days.",
     "ما العمل في أيام أفضل منه في هذه العشر.")], "day"),
 ("tarwiyah", "Day of Tarwiyah (8 Dhu al-Hijjah), Hajj begins", "يوم التروية (٨ ذي الحجة)، بدء الحج", 12, [8], "hadith",
  "The Prophet ﷺ went to Mina on this day and prayed there.", "خرج النبي ﷺ إلى منى في هذا اليوم وصلى بها.",
  [H("abudawud", 1911, "8th of Dhul-Hijjah", "The Messenger of Allah ﷺ prayed Dhuhr on the 8th, the Day of Tarwiyah, in Mina.",
     "صلى النبي ﷺ الظهر يوم التروية، الثامن من ذي الحجة، بمنى.")], "hajj"),
 ("arafah", "Day of Arafah (9 Dhu al-Hijjah)", "يوم عرفة (٩ ذي الحجة)", 12, [9], "hadith",
  "The standing at Arafah for the pilgrims, and a day of fasting for others, named in the hadith.",
  "وقوف الحجاج بعرفة، وهو يوم صيام لغير الحاج ذكره الحديث.", fasting("arafah") + fasting("arafah", "dateSource"), "hajj"),
 ("eid_adha", "Eid al-Adha, Day of Nahr (10 Dhu al-Hijjah)", "عيد الأضحى، يوم النحر (١٠ ذي الحجة)", 12, [10], "hadith",
  "The Day of Nahr is the 10th of Dhu al-Hijjah; Al-Adha is the day people sacrifice.",
  "يوم النحر هو العاشر من ذي الحجة، والأضحى يوم يضحي الناس.",
  [H("bukhari", 369, "10th of Dhul-Hijja", "The Day of Nahr is the 10th of Dhu al-Hijjah.", "يوم النحر هو العاشر من ذي الحجة."), FITR], "hajj"),
 ("tashriq", "Days of Tashriq (11 to 13 Dhu al-Hijjah)", "أيام التشريق (١١ إلى ١٣ ذي الحجة)", 12, [11, 12, 13], "hadith",
  "Days of eating and drinking; the Prophet ﷺ stoned the jamra on the 11th, 12th and 13th.",
  "أيام أكل وشرب، ورمى النبي ﷺ الجمار في الحادي عشر والثاني عشر والثالث عشر.",
  [H("muslim", 2677, "days of Tashriq are the days of eating and drinking", "The days of Tashriq are days of eating and drinking.", "أيام التشريق أيام أكل وشرب."),
   H("muslim", 3141, "11th, 12th and 13th", "He threw pebbles at the jamra on the 11th, 12th and 13th of Dhu al-Hijjah after the sun had declined.",
     "رمى الجمرة في اليوم الحادي عشر والثاني عشر والثالث عشر بعد الزوال.")], "hajj"),
 ("white_days", "The white days (13, 14, 15 of each month)", "الأيام البيض (١٣ و١٤ و١٥ من كل شهر)", 0, [13, 14, 15], "hadith",
  "Voluntary fasting on these days of every Hijri month.", "صيام تطوع في هذه الأيام من كل شهر هجري.", WHITE, "day"),
]

out = {"source": "hadith-api pinned commit " + MANIFEST["commit"], "events": []}
for (i, te, ta, month, days, status, ne, na, hs, kind) in EVENTS:
    assert status in ("hadith", "hadith_event", "none"), i
    assert (status == "none") == (not hs) or status == "none" and not hs, i
    if status != "none":
        assert hs, f"{i}: status {status} needs a hadith"
    out["events"].append({"id": i, "titleEn": te, "titleAr": ta, "month": month, "days": days,
                          "status": status, "noteEn": ne, "noteAr": na, "kind": kind, "hadith": hs})
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/islamic_events.json", "w", encoding="utf-8").write(raw)
open("assets/data/islamic_events.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print(len(out["events"]), "events,", len(raw), "bytes")
