#!/usr/bin/env python3
"""Builds assets/data/adhkar.json: everyday adhkar and duas, each one a hadith
from the pinned hadith-api editions (assets/data/hadith_manifest.json).

NOTHING here is written from memory except the builder's one-line summaries
(claimEn / claimAr, shown as unreviewed). For every entry the script:
  * loads the hadith by book and number and checks that its English text
    contains the phrase listed (a wrong number fails the build);
  * copies the Arabic and English text, book, number and the grading
    authorities exactly as the dataset has them (no grade is hidden or
    promoted);
  * sets showEn / showAr (where the collapsed card opens) to a VERBATIM tail
    of the text that starts at an anchor. The Arabic anchor is matched
    ignoring vowel marks. If an anchor is not found the card simply opens at
    the start and the script prints a warning: nothing is guessed;
  * keeps `count` only when the hadith text itself states the number
    (countPhrase must appear in the English text), otherwise it is null.
Quran-based adhkar point to a surah and ayah range of the bundled Tanzil text
(unmodified) and are paired with the hadith that says to recite them.
Run (editions are downloaded to ADHKAR_CACHE, sha256 checked against the
manifest):  python3 tool/make_adhkar.py
"""
import hashlib, json, os, re, urllib.request

CACHE = os.environ.get("ADHKAR_CACHE", "/tmp/hadith_guide_cache")
MANIFEST = json.load(open("assets/data/hadith_manifest.json"))
BOOKS = {b["id"]: b for b in MANIFEST["books"]}
TASHKEEL = re.compile("[ؐ-ًؚ-ٰٟۖ-ۭـ]")

def edition(book, lang):
    os.makedirs(CACHE, exist_ok=True)
    f = f"{CACHE}/{lang}-{book}.json"
    if not os.path.exists(f):
        urllib.request.urlretrieve(BOOKS[book]["files"][lang]["url"], f)
    raw = open(f, "rb").read()
    assert hashlib.sha256(raw).hexdigest() == BOOKS[book]["files"][lang]["sha256"], f"{f} sha mismatch"
    return {h["hadithnumber"]: h for h in json.loads(raw)["hadiths"]}

def ar_tail(text, anchor):
    """Verbatim tail of `text` from the first match of `anchor`, ignoring marks."""
    fold = {"أ": "ا", "إ": "ا", "آ": "ا", "ٱ": "ا", "ى": "ي"}
    stripped, idx = [], []
    for i, ch in enumerate(text):
        if not TASHKEEL.match(ch):
            stripped.append(fold.get(ch, ch)); idx.append(i)
    s = "".join(stripped)
    pos = s.find("".join(fold.get(ch, ch) for ch in anchor))
    return None if pos < 0 else text[idx[pos]:].strip()

# (category, book, number, english phrase that must appear,
#  english anchor for showEn or "", arabic anchor (no marks) or "",
#  count phrase or None, count, claimEn, claimAr)
E_=lambda *a: a
ITEMS = [
 # ---- morning and evening
 ("morning", "bukhari", 6306, "most superior way of asking for forgiveness", "Allahumma anta Rabbi", "اللهم انت ربي", None, None,
  "The best way to ask Allah for forgiveness (Sayyid al-Istighfar).", "أفضل صيغ الاستغفار (سيد الاستغفار)."),
 ("morning", "tirmidhi", 3392, "Knower of the Unseen", "O Allah Knower", "اللهم عالم الغيب", None, None,
  "A supplication taught to Abu Bakr to say in the morning and evening.", "دعاء علّمه النبي ﷺ لأبي بكر ليقوله صباحًا ومساءً."),
 ("morning", "ibnmajah", 3869, "la yadurru", "Bismillahil-ladhi", "بسم الله الذي لا يضر", "three times", 3,
  "Said three times in the morning and evening: nothing harms with His name.", "يقال ثلاث مرات صباحًا ومساءً: بسم الله الذي لا يضر مع اسمه شيء."),
 ("morning", "ibnmajah", 3868, "Allahumma bika asbahna", "Allahumma bika asbahna", "اللهم بك اصبحنا", None, None,
  "The morning supplication: by You we reach the morning and by You the evening.", "دعاء الصباح: اللهم بك أصبحنا وبك أمسينا."),
 ("morning", "bukhari", 6405, "one hundred times a day", "Subhan Allah wa bihamdihi", "سبحان الله وبحمده", "one hundred times", 100,
  "Whoever says Subhan Allah wa bihamdihi 100 times a day is forgiven his sins.", "من قال سبحان الله وبحمده مئة مرة في اليوم غُفرت خطاياه."),
 ("morning", "tirmidhi", 2879, "Ayat Al-Kursi", "Ha Mim", "", None, None,
  "Ha Mim Al-Mu'min (40:1-3) and Ayat al-Kursi in the morning: protected until evening.", "من قرأ في الصباح آيات من أول غافر وآية الكرسي حُفظ حتى يمسي."),
 # ---- sleep and waking
 ("sleep", "bukhari", 6324, "Bismika Allahumma amutu", "Bismika Allahumma", "باسمك اللهم", None, None,
  "On going to bed: With Your name, O Allah, I die and I live. On waking: praise to Allah who gave us life after death.", "عند النوم: باسمك اللهم أموت وأحيا. وعند الاستيقاظ: الحمد لله الذي أحيانا بعد ما أماتنا."),
 ("sleep", "bukhari", 247, "Allahumma aslamtu wajhi", "Allahumma aslamtu", "اللهم اسلمت", None, None,
  "At bedtime: make wudu, lie on the right side and say this supplication.", "عند النوم: توضأ واضطجع على شقك الأيمن وقل هذا الدعاء."),
 ("sleep", "muslim", 6894, "fed us, provided us drink", "Praise is due to Allah Who fed us", "الحمد لله الذي اطعمنا", None, None,
  "On going to bed: praise to Allah who fed us, gave us drink and gave us shelter.", "عند النوم: الحمد لله الذي أطعمنا وسقانا وكفانا وآوانا."),
 ("sleep", "bukhari", 5010, "recite Ayat-al-Kursi", "When you go to your bed", "", None, None,
  "Reciting Ayat al-Kursi (2:255) at bedtime: a guardian from Allah stays with you until morning.", "من قرأ آية الكرسي عند النوم لم يزل عليه من الله حافظ حتى يصبح."),
 ("sleep", "bukhari", 5009, "last two Verses of Surat Al-Baqara", "If somebody recited", "", None, None,
  "The last two verses of Surat al-Baqarah (2:285-286) at night are sufficient for him.", "من قرأ آخر آيتين من سورة البقرة في ليلة كفتاه."),
 # ---- leaving and entering
 ("home", "tirmidhi", 3426, "I place my trust in Allah", "In the Name of Allah", "بسم الله توكلت", None, None,
  "On leaving the house: in the name of Allah, I place my trust in Allah.", "عند الخروج من البيت: بسم الله توكلت على الله ولا حول ولا قوة إلا بالله."),
 ("home", "tirmidhi", 3427, "slipping unintentionally", "In the Name of Allah", "", None, None,
  "On leaving the house: seeking refuge from slipping or going astray.", "عند الخروج من البيت: الاستعاذة من الزلل والضلال."),
 ("home", "tirmidhi", 950, "Wahdahu la", "Allahu Akbar", "", None, None,
  "Returning from a journey: Allahu Akbar three times, then the supplication.", "عند العودة من السفر: التكبير ثلاثًا ثم الدعاء."),
 ("home", "muslim", 3275, "mounted his camel while setting out on a journey", "whenever Allah's Messenger", "", "thrice", 3,
  "On mounting for a journey: Allahu Akbar three times, then the supplication for the ride and the journey.", "عند ركوب الدابة للسفر: التكبير ثلاثًا ثم دعاء الركوب والسفر."),
 ("home", "tirmidhi", 3446, "Glory is to Him Who has subjected this to us", "Glory is to Him", "", None, None,
  "On mounting: Bismillah, Alhamdulillah, then Glory to Him who has subjected this to us.", "عند الركوب: بسم الله، الحمد لله، سبحان الذي سخر لنا هذا."),
 # ---- mosque and prayer
 ("mosque", "ibnmajah", 772, "open to me the gates of Your mercy", "Allahummaftah", "اللهم افتح لي ابواب رحمتك", None, None,
  "On entering the mosque: send peace upon the Prophet, then ask Allah to open the gates of His mercy.", "عند دخول المسجد: الصلاة على النبي ﷺ ثم سؤال الله أن يفتح أبواب رحمته."),
 ("mosque", "tirmidhi", 210, "Radittu Billahi", "Wa Ana Ashadu", "", None, None,
  "After the call to prayer: the testimony and being pleased with Allah as Lord.", "بعد الأذان: الشهادتان والرضا بالله ربًا."),
 ("mosque", "tirmidhi", 284, "Allahummaghfir li, warhamni", "Allahummaghfir", "", None, None,
  "Between the two prostrations: ask for forgiveness, mercy, guidance and provision.", "بين السجدتين: سؤال المغفرة والرحمة والجبر والهداية والرزق."),
 ("mosque", "bukhari", 6357, "Allahumma salli", "Allahumma salli", "اللهم صل", None, None,
  "How to send blessings (salawat) on the Prophet ﷺ.", "كيفية الصلاة على النبي ﷺ."),
 # ---- wudu and toilet
 ("wudu", "bukhari", 142, "khubuthi wal khaba", "Allah-umma inni", "", None, None,
  "On entering the toilet: seek refuge with Allah from evil.", "عند دخول الخلاء: الاستعاذة بالله من الخبث والخبائث."),
 ("wudu", "tirmidhi", 55, "Ashhadu an la ilaha illallah", "Ashhadu an la ilaha", "اشهد ان لا اله الا الله", None, None,
  "After wudu: the testimony of faith and a supplication.", "بعد الوضوء: الشهادتان والدعاء."),
 # ---- food
 ("food", "ibnmajah", 3322, "Allahumma barik lana", "Allahumma barik", "", None, None,
  "When given food: ask Allah to bless it and provide better.", "عند الطعام: اللهم بارك لنا فيه وارزقنا خيرًا منه."),
 ("food", "ibnmajah", 3283, "Praise is to Allah Who has fed us", "Al-hamdu lillahil-ladhi", "", None, None,
  "After eating: praise to Allah who fed us, gave us drink and made us Muslims.", "بعد الطعام: الحمد لله الذي أطعمنا وسقانا وجعلنا مسلمين."),
 ("food", "abudawud", 2357, "Thirst has gone", "Thirst has gone", "", None, None,
  "On breaking the fast: the thirst has gone, the veins are moistened and the reward is certain.", "عند الإفطار: ذهب الظمأ وابتلت العروق وثبت الأجر."),
 # ---- weather
 ("weather", "bukhari", 1032, "Let it be a strong fruitful rain", "Whenever Allah's Messenger", "", None, None,
  "When he saw rain he said: O Allah, let it be a strong, fruitful rain.", "كان إذا رأى المطر قال: اللهم صيبًا نافعًا."),
 ("weather", "nasai", 1523, "Sayyiban nafi", "Allahummaj", "", None, None,
  "When it rains: O Allah, make it beneficial rain.", "عند المطر: اللهم صيبًا نافعًا."),
 # ---- Friday (a sunnah, not a dhikr; kept out of the daily pool)
 ("friday", "bukhari", 877, "Friday (prayers) should take a bath", "Anyone of you attending", "", None, None,
  "Whoever attends the Friday prayer should take a bath.", "من أتى الجمعة فليغتسل."),
 ("friday", "muslim", 550, "Friday prayer to", "Five prayers", "", None, None,
  "The five prayers and one Friday prayer to the next expiate the sins between them.", "الصلوات الخمس والجمعة إلى الجمعة مكفّرات لما بينهن."),
 # ---- worry and need
 ("need", "nasai", 5449, "minal-hammi, wal-hazani", "Allahumma inni a'udhu", "", None, None,
  "A supplication the Prophet ﷺ never omitted: refuge from worry, grief, weakness, laziness and debt.", "دعاء لم يكن النبي ﷺ يتركه: الاستعاذة من الهم والحزن والعجز والكسل والدين."),
 ("need", "ibnmajah", 3824, "La hawla wa la quwwata", "La hawla", "", None, None,
  "La hawla wa la quwwata illa billah: no power and no strength except with Allah.", "لا حول ولا قوة إلا بالله."),
 ("need", "bukhari", 6382, "Istikhara", "", "", None, None,
  "Istikhara: two voluntary rak'ahs, then the supplication, before an important decision.", "الاستخارة: ركعتان من غير الفريضة ثم الدعاء قبل اتخاذ القرار."),
]
CATS = [
 ("morning", "Morning and evening", "الصباح والمساء"),
 ("sleep", "Sleep and waking", "النوم والاستيقاظ"),
 ("home", "Home and travel", "البيت والسفر"),
 ("mosque", "Mosque and prayer", "المسجد والصلاة"),
 ("wudu", "Wudu and toilet", "الوضوء والخلاء"),
 ("food", "Food and fasting", "الطعام والصيام"),
 ("weather", "Rain", "المطر"),
 ("friday", "Friday", "يوم الجمعة"),
 ("need", "Worry, need and decisions", "الهم والحاجة والاستخارة"),
]
# Quran-based adhkar: (surah, from, to, titleEn, titleAr, hadith ref in ITEMS)
QURAN = [
 ("sleep", 2, 255, 255, "Ayat al-Kursi", "آية الكرسي", ("bukhari", 5010)),
 ("sleep", 2, 285, 286, "The last two verses of Surat al-Baqarah", "آخر آيتين من سورة البقرة", ("bukhari", 5009)),
]

def item(cat, book, n, phrase, en_anchor, ar_anchor, count_phrase, count, claim_en, claim_ar):
    en = edition(book, "eng")[n]
    ar = edition(book, "ara").get(n)
    text = en["text"].strip()
    assert phrase.lower() in text.lower(), f"{book} {n}: {phrase!r} not in: {text[:140]!r}"
    if count_phrase:
        assert count_phrase.lower() in text.lower(), f"{book} {n}: count phrase {count_phrase!r} missing"
    show_en = ""
    if en_anchor:
        i = text.lower().find(en_anchor.lower())
        if i < 0:
            print(f"warn: {book} {n}: English anchor {en_anchor!r} not found, opens at start")
        else:
            show_en = text[i:]
    show_ar = ""
    if ar_anchor and ar:
        t = ar_tail(ar["text"].strip(), ar_anchor)
        if t is None:
            print(f"warn: {book} {n}: Arabic anchor {ar_anchor!r} not found, opens at start")
        else:
            show_ar = t
    if not show_ar and ar:
        # No hand-picked anchor: open at the first "the Messenger of Allah said"
        # style phrase, which skips the chain of narrators. Still a verbatim
        # tail; if nothing matches the card opens at the start.
        best = None
        for a in ("قال رسول الله", "قال النبي", "ان رسول الله", "سمعت رسول الله", "عن النبي"):
            t = ar_tail(ar["text"].strip(), a)
            if t is not None and (best is None or len(t) > len(best)):
                best = t
        if best and len(best) >= 25:
            show_ar = best
    grades = [{"by": g["name"], "grade": g["grade"]} for g in (en.get("grades") or (ar or {}).get("grades") or [])]
    return {"cat": cat, "book": book, "bookName": BOOKS[book]["name"], "bookNameAr": BOOKS[book]["nameAr"],
            "n": n, "inBook": en["reference"]["hadith"], "chapter": en["reference"]["book"],
            "ar": (ar["text"].strip() if ar else ""), "en": text, "grades": grades,
            "claimEn": claim_en, "claimAr": claim_ar, "showEn": show_en, "showAr": show_ar,
            "count": count}

# ---- worship guides (2.2): wudu and the voluntary prayers, same hadith-backed
# method. Scholarly differences are NOT written here: no source was opened for
# them, so the app states that as a gap.
GUIDE_ITEMS = [
 ("wudu", "muslim", 539, "three times", "", "", None, None,
  "How 'Uthman performed wudu, which he said was the wudu of the Messenger of Allah \ufdfa: washing each part, three times.", "وصف عثمان رضي الله عنه وضوء رسول الله \ufdfa: غسل الأعضاء ثلاثًا."),
 ("wudu", "bukhari", 135, "Hadath", "", "", None, None,
  "The prayer of a person who has broken wudu is not accepted until he performs wudu.", "لا تُقبل صلاة من أحدث حتى يتوضأ."),
 ("wudu", "tirmidhi", 22, "Siwak for each prayer", "If it were not", "", None, None,
  "The Prophet \ufdfa said he would have ordered the siwak for every prayer, were it not hard on his nation.", "قال النبي \ufdfa لولا أن أشق على أمتي لأمرتهم بالسواك عند كل صلاة."),
 ("duha", "bukhari", 1103, "Duha", "", "", None, None,
  "Umm Hani saw the Prophet \ufdfa pray Duha (the forenoon prayer).", "رأت أم هانئ النبي \ufdfa يصلي الضحى."),
 ("duha", "abudawud", 1286, "Duha", "", "", None, None,
  "Abu Dharr: two rak'ahs of Duha are sufficient in place of the charity owed for every joint of the body.", "عن أبي ذر: ركعتا الضحى تجزئ عن صدقات مفاصل الجسد."),
 ("tahajjud", "nasai", 1614, "best prayer after the obligatory", "The best prayer", "", None, None,
  "The best prayer after the obligatory prayers is the prayer at night.", "أفضل الصلاة بعد الفريضة صلاة الليل."),
 ("tahajjud", "bukhari", 6321, "last third of the night", "When it is the last third", "", None, None,
  "In the last third of the night our Lord descends and asks: who is calling on Me that I may answer?", "في الثلث الأخير من الليل ينزل ربنا فيقول: من يدعوني فأستجيب له؟"),
 ("tahajjud", "bukhari", 472, "Pray two rak`at at a time", "Pray two rak`at", "", None, None,
  "The night prayer is prayed two rak'ahs at a time.", "صلاة الليل مثنى مثنى."),
 ("witr", "bukhari", 998, "Make witr as your last prayer at night", "Make witr", "", None, None,
  "Make Witr the last prayer of the night.", "اجعلوا آخر صلاتكم بالليل وترًا."),
 ("witr", "muslim", 1757, "Witr is a rak'ah at the end", "Witr is", "", None, None,
  "Witr is one rak'ah at the end of the prayer.", "الوتر ركعة من آخر الليل."),
 ("witr", "tirmidhi", 453, "Al-Witr is not incumbent", "Al-Witr is not", "", None, None,
  "Ali: Witr is not like the obligatory prayers but a Sunnah of the Messenger of Allah \ufdfa.", "قال علي: الوتر ليس كهيئة المكتوبة ولكنه سنة رسول الله \ufdfa."),
 ("istikhara", "bukhari", 6382, "Istikhara", "The Prophet", "", None, None,
  "Istikhara: two voluntary rak'ahs, then the supplication, before an important decision.", "الاستخارة: ركعتان من غير الفريضة ثم الدعاء قبل اتخاذ القرار."),
]
GUIDE_CATS = [
 ("wudu", "Wudu", "الوضوء"),
 ("duha", "Duha (forenoon prayer)", "صلاة الضحى"),
 ("tahajjud", "Night prayer (Tahajjud)", "قيام الليل (التهجد)"),
 ("witr", "Witr", "الوتر"),
 ("istikhara", "Istikhara", "الاستخارة"),
]
g_items = [item(*r) for r in GUIDE_ITEMS]
g_out = {"source": "hadith-api pinned commit " + MANIFEST["commit"],
         "categories": [{"id": i, "titleEn": e, "titleAr": a, "items": [x for x in g_items if x["cat"] == i]} for i, e, a in GUIDE_CATS],
         "quran": []}
g_raw = json.dumps(g_out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/worship_guides.json", "w", encoding="utf-8").write(g_raw)
open("assets/data/worship_guides.sha256", "w").write(hashlib.sha256(g_raw.encode()).hexdigest())
print("guides:", {c["id"]: len(c["items"]) for c in g_out["categories"]})

out = {"source": "hadith-api pinned commit " + MANIFEST["commit"], "categories": []}
items = [item(*r) for r in ITEMS]
# Grading rule (applies to every entry): the dataset's gradings are copied
# as they are; an entry is left out only when EVERY grading it carries is
# Da'if (weak). Entries without gradings (Bukhari, Muslim) stay.
kept = []
for i in items:
    if i["grades"] and all(g["grade"].lower().startswith("da") for g in i["grades"]):
        print(f"dropped (all gradings weak): {i['book']} {i['n']}")
    else:
        kept.append(i)
items = kept
for cid, en, ar in CATS:
    out["categories"].append({"id": cid, "titleEn": en, "titleAr": ar, "items": [i for i in items if i["cat"] == cid]})
out["quran"] = [{"cat": c, "surah": s, "from": a, "to": b, "titleEn": te, "titleAr": ta,
                 "hadith": {"book": bk, "n": n}} for c, s, a, b, te, ta, (bk, n) in QURAN]
for q in out["quran"]:
    assert any(i["book"] == q["hadith"]["book"] and i["n"] == q["hadith"]["n"] for i in items), q
raw = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
open("assets/data/adhkar.json", "w", encoding="utf-8").write(raw)
open("assets/data/adhkar.sha256", "w").write(hashlib.sha256(raw.encode()).hexdigest())
print({c["id"]: len(c["items"]) for c in out["categories"]}, len(raw), "bytes")
