// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مسلم';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navWorship => 'العبادة';

  @override
  String get navExplore => 'استكشاف';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get nextPrayer => 'الصلاة القادمة';

  @override
  String timeRemaining(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'بعد $hoursString س $minutesString د';
  }

  @override
  String get chooseLocation => 'اختر موقعك';

  @override
  String get chooseLocationHint =>
      'تحتاج مواقيت الصلاة إلى مكان. لا نخمّن شيئاً.';

  @override
  String get chooseMethod => 'اختر طريقة الحساب';

  @override
  String get chooseMethodHint =>
      'تختلف الطرق بحسب المنطقة. اختر ما تتبعه جماعتك.';

  @override
  String methodLabel(String name) {
    return 'الطريقة: $name';
  }

  @override
  String get estimatedTime => 'تقديري (خطوط العرض العليا)';

  @override
  String get unavailableTime => 'غير متاح في هذا المكان والتاريخ';

  @override
  String get continueReading => 'تابع القراءة';

  @override
  String get startReading => 'ابدأ قراءة القرآن';

  @override
  String get surahsTitle => 'السور';

  @override
  String ayatCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString آيات';
  }

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String translatorBy(String name, String translator) {
    return 'الترجمة: $name ($translator)';
  }

  @override
  String get bookmarkAdd => 'إضافة علامة';

  @override
  String get noteAdd => 'إضافة ملاحظة';

  @override
  String get linkedHadith => 'حديث في قراءة هذه الآية';

  @override
  String get noteHint => 'ملاحظتك (تبقى على هذا الجهاز فقط)';

  @override
  String get noteSave => 'حفظ';

  @override
  String get noteCancel => 'إلغاء';

  @override
  String get noteDelete => 'حذف الملاحظة';

  @override
  String get libraryNotes => 'الملاحظات';

  @override
  String get libraryNotesEmpty =>
      'ملاحظاتك الخاصة على الآيات تظهر هنا. تبقى على هذا الجهاز ولا تُشارك.';

  @override
  String get bookmarkRemove => 'إزالة العلامة';

  @override
  String get playAyah => 'تشغيل الآية';

  @override
  String get stopAudio => 'إيقاف';

  @override
  String get audioUnsupported => 'تشغيل الصوت غير مدعوم على هذه المنصة بعد.';

  @override
  String get audioSurahOnly =>
      'لدى هذا القارئ ملفات سور كاملة فقط، لذلك لا تُميَّز الآيات.';

  @override
  String get worshipTitle => 'الوضوء والصلوات النافلة';

  @override
  String get qiblaTitle => 'القبلة';

  @override
  String qiblaBearing(String degrees) {
    return 'القبلة $degrees° من الشمال الحقيقي';
  }

  @override
  String qiblaDistance(String km) {
    return '$km كم إلى الكعبة';
  }

  @override
  String get qiblaNoCompass =>
      'لا توجد بوصلة في هذا الجهاز. استعمل الزاوية أعلاه مع خريطة أو بوصلة.';

  @override
  String get calendarTitle => 'التقويم الهجري';

  @override
  String get calendarRowHint => 'المناسبات ورمضان والعيد والحج وأيام الصيام';

  @override
  String get calendarToday => 'اليوم';

  @override
  String get calendarThisMonth => 'في هذا الشهر';

  @override
  String get calendarNothing => 'لا شيء مُعلَّم في هذا اليوم.';

  @override
  String get calendarFriday => 'الجمعة';

  @override
  String get calendarRamadan => 'رمضان';

  @override
  String get calendarFastingMonday => 'الاثنين: صيام تطوع ذكره الحديث';

  @override
  String get calendarFastingLink => 'أيام الصيام وأحاديثها';

  @override
  String get calendarNote =>
      'التواريخ من تقويم أم القرى الحسابي. وحيث يُعتمد على رؤية الهلال قد يختلف اليوم بيوم واحد، والعيدان يتبعان الرؤية. يبيّن كل حدث درجة توثيقه. الأحاديث بالدرجات التي في المجموعة، والملخصات القصيرة من عندنا ولم تُراجَع.';

  @override
  String get adhkarTitle => 'الأذكار والأدعية';

  @override
  String get adhkarRowHint => 'أدعية من الحديث حسب أوقات اليوم';

  @override
  String get adhkarFavourites => 'المفضّلة';

  @override
  String get adhkarNoFavourites => 'ضع نجمة على ذكر ليظهر هنا.';

  @override
  String get adhkarDoneToday => 'قلته اليوم';

  @override
  String get adhkarMarkDone => 'علّمه بأنك قلته اليوم';

  @override
  String get adhkarStar => 'نجمة';

  @override
  String adhkarCountLine(String n) {
    return 'العدد كما في الحديث: $n';
  }

  @override
  String get adhkarOpenCounter => 'افتح العدّاد';

  @override
  String get adhkarQuranRead => 'من القرآن الكريم (نص تنزيل دون تغيير)';

  @override
  String get adhkarQuranHadith => 'الحديث الذي يأمر بقراءتها:';

  @override
  String get adhkarNote =>
      'كل ذكر هنا حديث من كتب الحديث مع الدرجات التي في المجموعة. الأحاديث التي ضعّفتها كل الدرجات المذكورة محذوفة. الملخصات القصيرة من عندنا ولم تُراجَع. لا يظهر العدد إلا إذا ذكره الحديث. نجومك وعلاماتك تبقى في هذا الجهاز، ويبدأ كل يوم من جديد.';

  @override
  String get sunnahOfDayTitle => 'ذكر اليوم';

  @override
  String get sunnahOfDayNote =>
      'يُختار حسب اليوم من الأذكار الموثّقة. لم يُراجَع هذا الاختيار بعد.';

  @override
  String get sunnahFridayTitle => 'يوم الجمعة';

  @override
  String get sunnahFridayNote =>
      'حديثان عن يوم الجمعة. لم تُراجَع هذه الملخصات بعد.';

  @override
  String get worshipRowHint => 'الوضوء والضحى وقيام الليل والوتر والاستخارة';

  @override
  String get worshipDifferences =>
      'مواضع اختلاف العلماء (مثل عدد الركعات أو وجوب الصلاة): لا تُذكر هنا لأنه لم يُفتح ويُقرأ مصدر لها بعد.';

  @override
  String get worshipNote =>
      'كل نقطة حديث من كتب الحديث مع الدرجات التي في المجموعة. الملخصات القصيرة من عندنا ولم تُراجَع.';

  @override
  String get calendarUpcoming => 'القادم';

  @override
  String get calendarStatusHadith => 'من حديث';

  @override
  String get calendarStatusHadithEvent => 'ذكره حديث، وتاريخه بحسب التقويم';

  @override
  String get calendarStatusNone =>
      'يحييه كثيرون؛ لم يُراجَع له مصدر بعد والعلماء مختلفون';

  @override
  String get calendarInMonth => 'هذا الشهر';

  @override
  String get calendarLegend =>
      'النقطة المملوءة: لها حديث. الحلقة: يحييها كثيرون ولم يُراجَع لها مصدر بعد.';

  @override
  String get audioTryInsteadNote =>
      'لهذه القراءة فقط. يبقى قارئك المختار هو الافتراضي لكل ما سواها.';

  @override
  String get worshipHubIntro => 'ممارستك اليومية، مرتّبة.';

  @override
  String get worshipSecDaily => 'كل يوم';

  @override
  String get worshipSecPrayer => 'الصلاة والقرآن';

  @override
  String get worshipSecTime => 'الوقت والصيام';

  @override
  String get worshipSecQuran => 'ممارسة القرآن';

  @override
  String get shortcutsTitle => 'اختصارات';

  @override
  String get shortcutsAll => 'كل العبادات';

  @override
  String get libraryStories => 'القصص';

  @override
  String get libraryStoriesHint => 'سورة يوسف، من القرآن وحده';

  @override
  String get librarySoon => 'قريبًا بعد المراجعة';

  @override
  String get quranBookmarksRow => 'العلامات';

  @override
  String get calendarTabMonth => 'الشهر';

  @override
  String get calendarTabEvents => 'المناسبات';

  @override
  String get calendarAllEvents => 'كل المناسبات حسب الشهر';

  @override
  String get calendarShowHadith => 'اعرض الحديث';

  @override
  String get khatmTileHint => 'أتمّ في عدد أيام أو بحسب وقتك اليومي';

  @override
  String get hijriCalculated => 'حساب أم القرى';

  @override
  String prayerMarkLabel(String prayer) {
    return 'تعليم $prayer كمُصلّاة';
  }

  @override
  String prayerMarkedCount(int count) {
    return '$count من 5 معلَّمة';
  }

  @override
  String get prayerMarkPrivate =>
      'خاص بهذا الجهاز. بلا سلاسل ولا تذكيرات بشأنه.';

  @override
  String get prayerHistoryTitle => 'سجل الصلاة';

  @override
  String get prayerHistoryHint =>
      'الأيام التي لم تُعلَّم تبقى فارغة ببساطة. لا يُحسب عليك شيء ولا توجد سلاسل متتالية.';

  @override
  String prayerHistoryDay(int marked) {
    return '$marked من 5 معلَّمة';
  }

  @override
  String get ramadanTitle => 'رمضان';

  @override
  String ramadanDay(int day) {
    return 'اليوم $day من رمضان (حسابي)';
  }

  @override
  String get ramadanSuhoorEnds => 'انتهاء السحور';

  @override
  String get ramadanIftar => 'الإفطار';

  @override
  String get ramadanFastedToday => 'صمتُ هذا اليوم';

  @override
  String ramadanFastedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا معلَّمًا في هذا الرمضان',
      few: '$count أيام معلَّمة في هذا الرمضان',
      two: 'يومان معلَّمان في هذا الرمضان',
      one: 'يوم واحد معلَّم في هذا الرمضان',
      zero: 'لا أيام معلَّمة في هذا الرمضان',
    );
    return '$_temp0';
  }

  @override
  String get ramadanNote =>
      'ينتهي السحور عند وقت الفجر والإفطار عند وقت المغرب المعروضين أعلاه حسب الطريقة التي اخترتها. خاص بهذا الجهاز. بلا سلاسل.';

  @override
  String get fastingDaysTitle => 'أيام الصيام';

  @override
  String get fastingDaysRowHint => 'أيام تطوع ذكرتها الأحاديث';

  @override
  String get fastingDaysNote =>
      'كل يوم مذكور في حديث من كتب الحديث. العناوين والملخصات القصيرة من عندنا ولم تُراجَع. التواريخ من التقويم الهجري الحسابي وقد تختلف بيوم حيث يُعتمد على رؤية الهلال.';

  @override
  String fastingNext(String date) {
    return 'القادم: $date';
  }

  @override
  String get fastingEveryMonday => 'كل يوم اثنين';

  @override
  String fastingMonth(String month) {
    return 'خلال شهر $month';
  }

  @override
  String get fastingDateFrom => 'مصدر التاريخ:';

  @override
  String get fastingMonthlyNote =>
      'أي ثلاثة أيام: تذكر الأحاديث أدناه الثالث عشر والرابع عشر والخامس عشر (الأيام البيض).';

  @override
  String get fastingPatternNote => 'نمط لا تاريخ: يوم صيام ويوم إفطار.';

  @override
  String get fastingEidNote =>
      'الحديث أدناه ينهى عن الصيام في يومي العيد. وتاريخهما يتبع التقويم ورؤية الهلال؛ انظر التقويم الهجري.';

  @override
  String get khatmModeDays => 'بالأيام';

  @override
  String get khatmModeTime => 'بالوقت اليومي';

  @override
  String khatmMinutes(int count) {
    return '$count دقيقة يوميًا';
  }

  @override
  String get khatmPaceLabel => 'سرعة قراءتك. غيّرها لتناسب قراءتك.';

  @override
  String khatmPace(String pace) {
    return '$pace آية في الدقيقة';
  }

  @override
  String khatmResultDays(int days, int ayat) {
    return 'نحو $days يومًا، قرابة $ayat آية في اليوم';
  }

  @override
  String get khatmSplitTitle => 'توزيع قراءة اليوم';

  @override
  String get khatmSplitOne => 'جلسة واحدة';

  @override
  String get khatmSplitPrayers => 'بعد كل صلاة (أوقات التطبيق)';

  @override
  String get khatmSplitCustom => 'في أوقات أختارها';

  @override
  String get khatmAddTime => 'إضافة وقت';

  @override
  String get khatmNeedPrayerTimes =>
      'اختر موقعك وطريقتك لاستخدام أوقات الصلاة.';

  @override
  String get khatmBalance => 'متساوية بطول النص';

  @override
  String get khatmBalanceHint =>
      'يحمل كل يوم قدرًا متقاربًا من النص لا عددًا متساويًا من الآيات.';

  @override
  String get khatmOpenFull => 'افتح في المصحف الكامل';

  @override
  String get khatmSittings => 'جلسات اليوم';

  @override
  String khatmCatchUp(int day) {
    return 'أنت في اليوم $day. الخطة تنتظرك ولا يُحسب عليك شيء.';
  }

  @override
  String khatmDaysEstimate(int days) {
    return '$days يومًا';
  }

  @override
  String get khatmTitle => 'خطة ختمة القرآن';

  @override
  String get khatmHint =>
      'قسّم القرآن إلى قراءات يومية. اختر عدد الأيام أو المدة التي تستطيع القراءة فيها كل يوم.';

  @override
  String khatmDays(int count) {
    return '$count يومًا';
  }

  @override
  String get khatmStart => 'ابدأ الخطة';

  @override
  String khatmToday(int day, int total) {
    return 'اليوم $day من $total';
  }

  @override
  String khatmRange(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String get khatmOpen => 'افتح في القارئ';

  @override
  String get khatmMarkRead => 'تم قراءته';

  @override
  String get khatmRead => 'مقروء';

  @override
  String get khatmComplete => 'اكتملت الخطة';

  @override
  String get khatmRestart => 'ابدأ من جديد';

  @override
  String get khatmNext => 'القادم';

  @override
  String get khatmNote =>
      'حساب بسيط على عدد الآيات الفعلي. يُحفظ على هذا الجهاز فقط.';

  @override
  String get reciterSearch => 'ابحث عن قارئ';

  @override
  String reciterCount(int count) {
    return '$count تلاوة';
  }

  @override
  String reciterPartial(int count) {
    return '$count من 114 سورة متاحة';
  }

  @override
  String get audioNoSurah =>
      'لا يوجد لهذا القارئ تسجيل لهذه السورة في الفهرس. اختر قارئًا آخر.';

  @override
  String get reciterSource =>
      'التلاوات: mp3quran.net وشبكة إسلامك. التسجيلات ملك لقرّائها.';

  @override
  String get hadithTitle => 'الحديث';

  @override
  String get hadithOnDevice => 'على هذا الجهاز';

  @override
  String get hadithToDownload => 'حمّل مرة واحدة ثم اقرأ بلا إنترنت';

  @override
  String hadithDownload(String size) {
    return 'تحميل ($size م.ب)';
  }

  @override
  String get hadithDownloading => 'جارٍ التحميل';

  @override
  String get hadithDownloadFailed =>
      'فشل التحميل أو لم يجتز فحص السلامة. لم يُحفظ شيء.';

  @override
  String hadithCount(int count) {
    return '$count حديثًا';
  }

  @override
  String hadithRef(String book, String number) {
    return '$book، الحديث $number';
  }

  @override
  String get hadithGradings => 'الدرجات';

  @override
  String get hadithNoGrading =>
      'لا توجد درجة لهذا الحديث في البيانات، ولا يضيف التطبيق درجة من عنده.';

  @override
  String get hadithNoEnglish =>
      'لا توجد ترجمة إنجليزية لهذا الحديث في البيانات.';

  @override
  String get hadithSourceNote =>
      'النص من مجموعة hadith-api المفتوحة (إصدار مثبّت). تذكر مصادرها ولا تذكر كل مترجم، لذا تُعرض الترجمات غير مراجَعة. قارن بطبعة مطبوعة.';

  @override
  String get hadithDelete => 'إزالة من هذا الجهاز';

  @override
  String hadithChapter(int number) {
    return 'الباب $number';
  }

  @override
  String get hadithNoArabic => 'لا يوجد نص عربي لهذا الحديث في البيانات.';

  @override
  String get audioTryInstead => 'استمع بأحد هؤلاء بدلًا منه';

  @override
  String get studyTabExplanation => 'التفسير';

  @override
  String get studyTabTranslations => 'الترجمات';

  @override
  String get tafsirLoadFailed =>
      'تعذر تحميل التفسير. تحقق من الاتصال. بعد التحميل يبقى على جهازك.';

  @override
  String get tafsirNone => 'لا يوجد في هذا الكتاب تفسير لهذه الآية.';

  @override
  String get tafsirBooks => 'الكتاب';

  @override
  String tafsirSource(String name, String author) {
    return '$name، تأليف $author. من مجموعة tafsir-api المفتوحة التي تأخذه من quran.com. حقوق هذا النص غير مؤكدة. غير مراجَع. قد يشرح الكتاب مجموعة آيات معًا.';
  }

  @override
  String get azanCredit =>
      'الأذان الأول: «الأذان - دعوة المسلمين للصلاة» لعاقب عزيز (رفعه Atcovi)، CC0، ويكيميديا كومنز. الأذان الثاني: «أذان القارئ الشيخ محمد رفعت»، قدّمه مالك التطبيق؛ الترخيص غير مؤكد.';

  @override
  String get hadithCredit =>
      'الحديث: مجموعة hadith-api المفتوحة (إصدار مثبّت) التي تجمع النصوص العربية والترجمات الإنجليزية والدرجات المنسوبة لأصحابها من al-maktaba.org وsunnah.com وغيرها. لم يراجعها عالم.';

  @override
  String get tafsirCredit =>
      'التفسير: يصل عبر مجموعة tafsir-api المفتوحة (spa5k/tafsir_api، شيفرتها بترخيص MIT). تفسير الجلالين من altafsir.com؛ وابن كثير (المختصر) ومعارف القرآن والمختصر من مكتبة القرآن الشاملة (qul.tarteel.ai)؛ والنصوص منشورة أيضًا على quran.com التي تسمح شروطها بالاستعمال غير التجاري. هذا التطبيق مجاني وغير ربحي وغير تجاري. حقوق نصوص كل كتاب غير مؤكدة. غير مراجَعة.';

  @override
  String get seasonRamadan => 'رمضان مبارك';

  @override
  String get seasonEid => 'عيد مبارك';

  @override
  String get seasonHajj => 'لبيك اللهم لبيك';

  @override
  String get prayerGuideSunnah => 'سنن الصلاة';

  @override
  String get prayerGuideRecited => 'ما كان النبي ﷺ يقرأ';

  @override
  String get prayerGuideReminders => 'تذكير وفضائل';

  @override
  String get prayerGuideAfter => 'بعد الصلاة';

  @override
  String get prayerGuideNote =>
      'كل نقطة حديث من كتب الحديث مع مصدره واسم العالم الذي حكم عليه إن وُجد في البيانات. العناوين من عندنا ولم تُراجَع.';

  @override
  String get prayerGuideConfirms => 'ما يؤكد ذلك:';

  @override
  String get prayerGuideTap => 'عن هذه الصلاة';

  @override
  String get prayerGuideMore => 'اقرأ الحديث كاملًا';

  @override
  String get prayerGuideLess => 'عرض أقل';

  @override
  String get prayerGuideNoneYet => 'لم يُختر حديث لهذا الجزء بعد.';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get appearanceSystem => 'حسب الهاتف';

  @override
  String get appearanceLight => 'فاتح';

  @override
  String get appearanceDark => 'داكن';

  @override
  String get fullQuranTitle => 'المصحف كاملًا';

  @override
  String get fullQuranHint =>
      'اقرأ من البداية إلى النهاية دون الخروج من الصفحة.';

  @override
  String get fullQuranContinue => 'تابع من حيث توقفت';

  @override
  String get fullQuranEnd => 'لقد وصلت إلى نهاية القرآن الكريم.';

  @override
  String get fullQuranAgain => 'ابدأ من جديد';

  @override
  String get khatmDuaPending =>
      'سيُضاف هنا دعاء ختم القرآن بعد التأكد من نصه ومصدره.';

  @override
  String get fullQuranJump => 'اذهب إلى سورة';

  @override
  String get audioOnlyThisVerse => 'استمع إلى هذه الآية فقط';

  @override
  String get audioFromThisVerse => 'استمع من هذه الآية إلى نهاية السورة';

  @override
  String get audioPlaySurah => 'استمع إلى السورة';

  @override
  String get audioFromStart => 'استمع من البداية';

  @override
  String audioWholeSurahAsk(String surah) {
    return 'هل تريد الاستماع إلى سورة $surah كاملة؟';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get alertsExactOff =>
      'التنبيهات الدقيقة متوقفة، فقد تتأخر تنبيهات الصلاة حتى ساعة. اضغط هنا وفعّلها.';

  @override
  String get alertsOfferTitle => 'تنبيهات الصلاة';

  @override
  String get alertsOfferBody =>
      'هل تريد تفعيل التنبيهات للصلوات الخمس؟ الافتراضي خمس اهتزازات قصيرة عند وقت كل صلاة دون صوت (الآيفون لا يهتز بنمط، فيُصدر خمس نقرات قصيرة بدلًا منها). لتغييره افتح الإعدادات ثم تنبيهات الصلاة، واختر الأذان أو إشعارًا عاديًا أو الصمت لكل صلاة، أو أضف تذكيرًا قبلها.';

  @override
  String get alertsOfferYes => 'تفعيل';

  @override
  String get alertsOfferLater => 'ليس الآن';

  @override
  String get alertsOfferDone =>
      'التنبيهات مفعّلة بخمس اهتزازات. يمكنك تغييرها من الإعدادات ثم تنبيهات الصلاة.';

  @override
  String get soundHear => 'استمع إليها';

  @override
  String get soundStop => 'إيقاف';

  @override
  String get reciterHear => 'استمع إلى مقطع';

  @override
  String get hadithTopicsTitle => 'ابحث بالموضوع أو الشعور';

  @override
  String get hadithTopicsCardSub => 'الحزن، الكرم، العلم، الطهارة وغيرها';

  @override
  String get hadithTopicsHint => 'اكتب كلمة، مثل patience';

  @override
  String get hadithTopicsNote =>
      'تُستخرج النتائج من كلمات النص الإنجليزي وليس من تصنيف عالم. اقرأ الحديث كاملًا ودرجته دائمًا.';

  @override
  String get hadithTopicsNone => 'لا نتائج. جرّب كلمة أو موضوعًا آخر.';

  @override
  String hadithTopicsFound(int count, int books) {
    return 'وُجد $count حديثًا في $books كتبًا على هذا الجهاز';
  }

  @override
  String hadithTopicsMatched(String words) {
    return 'الكلمات المطابقة: $words';
  }

  @override
  String get hadithExplainTitle => 'الشرح';

  @override
  String get hadithExplainGap =>
      'شرح هذا الحديث غير متوفر بعد. سنضيف الشروح فقط من مصدر علمي يعتمده مراجعونا، فلا شيء هنا من كتابة التطبيق. اقرأ النص ودرجته الآن واسأل عالمًا موثوقًا.';

  @override
  String get contentLanguageLabel => 'لغة القرآن والصلوات والأسماء';

  @override
  String get contentLanguageHint =>
      'اختر لغة مختلفة هنا إن شئت، مثلًا قوائم بالإنجليزية وأسماء السور والصلوات والقرّاء بالعربية. التنبيهات تستخدم هذه اللغة أيضًا.';

  @override
  String get contentLanguageSame => 'مثل القوائم';

  @override
  String get reciterNoSurah =>
      'لم يسجّل هذا القارئ هذه السورة. اختر قارئًا آخر من الإعدادات.';

  @override
  String audioToEndOfJuz(int n) {
    return 'استمع من هذه الآية إلى نهاية الجزء $n';
  }

  @override
  String get transitionsSetting => 'الحركة';

  @override
  String get transitionsToggle => 'انتقالات الصفحات';

  @override
  String get transitionsHint =>
      'أوقفها لفتح الصفحات والنوافذ فورًا في كل مكان.';

  @override
  String get stopMarkSet => 'ضع علامة وقوف هنا';

  @override
  String get stopMarkRemove => 'أزل علامة الوقوف';

  @override
  String stopMarkDone(String ref) {
    return 'وُضعت علامة الوقوف عند $ref. تجدها في صفحة القرآن.';
  }

  @override
  String get stopMarkRowTitle => 'حيث توقفت';

  @override
  String stopMarkRowSub(String ref) {
    return '$ref، اضغط للمتابعة';
  }

  @override
  String get tasbihTitle => 'عدّاد التسبيح';

  @override
  String get tasbihHint => 'عدّاد بسيط. أنت تختار العدد المطلوب.';

  @override
  String get tasbihTap => 'اضغط للعد';

  @override
  String get tasbihTarget => 'العدد المطلوب';

  @override
  String get tasbihNoTarget => 'بلا حد';

  @override
  String get tasbihReached => 'اكتمل العدد';

  @override
  String get tasbihReset => 'إعادة';

  @override
  String tasbihOf(int target) {
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return 'من $targetString';
  }

  @override
  String qiblaDeclinationNote(String degrees) {
    return 'تم التصحيح للانحراف المغناطيسي ($degrees درجة) بنموذج تقريبي، وقد يبقى خطأ درجة أو أكثر. ابتعد عن المعادن والأجهزة.';
  }

  @override
  String get qiblaMagneticWarning =>
      'قراءات البوصلة مغناطيسية وقد تنحرف عدة درجات. ابتعد عن المعادن والأجهزة.';

  @override
  String get exploreTitle => 'استكشاف';

  @override
  String get exploreSoon =>
      'الحديث والسنة والقصص والتعلّم ستأتي في مراحل لاحقة، ولن تظهر إلا بعد التحقق من مصادرها ومراجعتها.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get locationLabel => 'الموقع';

  @override
  String get searchCity => 'ابحث عن مدينة';

  @override
  String get useMyLocation => 'استخدم موقعي الحالي';

  @override
  String get locationDenied =>
      'لم يُمنح إذن الموقع. ابحث عن مدينة بدلاً من ذلك.';

  @override
  String get methodSetting => 'طريقة الحساب';

  @override
  String get asrSetting => 'حساب العصر';

  @override
  String get asrStandard => 'القياسي (الشافعي والمالكي والحنبلي)';

  @override
  String get asrHanafi => 'الحنفي';

  @override
  String get methodMwl => 'رابطة العالم الإسلامي';

  @override
  String get methodIsna => 'الجمعية الإسلامية لأمريكا الشمالية';

  @override
  String get methodEgyptian => 'الهيئة المصرية العامة للمساحة';

  @override
  String get methodKarachi => 'جامعة العلوم الإسلامية بكراتشي';

  @override
  String get methodSingapore => 'مجلس الشؤون الدينية الإسلامية في سنغافورة';

  @override
  String get methodRussia => 'الإدارة الروحية لمسلمي روسيا';

  @override
  String methodAuto(String name) {
    return 'اختيرت لمنطقتك: $name. يمكنك تغييرها من الإعدادات.';
  }

  @override
  String get methodMakkah => 'أم القرى، مكة المكرمة';

  @override
  String get ramadanIshaNote =>
      'تضيف أم القرى 30 دقيقة إلى العشاء في رمضان. فعّل رمضان من الإعدادات.';

  @override
  String get translationsSetting => 'ترجمات القرآن';

  @override
  String get reciterSetting => 'القارئ';

  @override
  String get textSizeSetting => 'حجم الخط العربي';

  @override
  String get alertsSetting => 'تنبيهات الصلاة';

  @override
  String get alertStyleFiveTick => 'خمس اهتزازات';

  @override
  String get alertStyleAzan => 'الأذان الأول';

  @override
  String get alertStyleAzanRefaat => 'الأذان الثاني (الشيخ محمد رفعت)';

  @override
  String get alertFiveTickToggle => 'خمس اهتزازات قبل الصلاة بدقيقة';

  @override
  String alertOptionsFor(String prayer) {
    return 'صوت $prayer';
  }

  @override
  String get alertStyleStandard => 'إشعار عادي';

  @override
  String get alertStyleSilent => 'صامت';

  @override
  String get alertsAutoSaved => 'يُحفظ تلقائيًا.';

  @override
  String get alertsReliability =>
      'تعتمد التنبيهات على الهاتف: قد تؤخرها أو تلغيها قيود البطارية أو رفض إذن المنبّهات الدقيقة.';

  @override
  String get alertsUnsupported =>
      'التنبيهات المجدولة غير مدعومة على هذه المنصة.';

  @override
  String alertsApplied(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'تمت جدولة $countString تنبيهاً';
  }

  @override
  String get licencesTitle => 'المصادر والتراخيص';

  @override
  String get licencesIntro =>
      'كل محتوى ديني في التطبيق له مصدر مسجّل. لم تتم مراجعة أي شيء بعد.';

  @override
  String get quranTextCredit =>
      'نص القرآن: مشروع تنزيل (tanzil.net)، CC BY 3.0، دون تعديل.';

  @override
  String get translationsCredit =>
      'الترجمات: مشروع تنزيل (tanzil.net)، للاستخدام غير التجاري.';

  @override
  String get audioCredit =>
      'التلاوات: الشبكة الإسلامية (alquran.cloud). التسجيلات ملك لقرّائها وتُستعمل للأغراض الشخصية والتعليمية.';

  @override
  String get citiesCredit => 'المدن: GeoNames (geonames.org)، CC BY 4.0.';

  @override
  String get fontCredit => 'الخطوط: رخصة الخطوط المفتوحة SIL.';

  @override
  String get statusUnreviewed => 'لم تتم مراجعته';

  @override
  String get reportError => 'الإبلاغ عن خطأ';

  @override
  String get reportErrorHint =>
      'وجدت خطأً في آية أو ترجمة أو وقت؟ أبلغ مالك المشروع بالعنصر وبما هو خاطئ.';

  @override
  String get dataError => 'فشل التحقق من سلامة بيانات القرآن ولم يتم تحميلها.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get close => 'إغلاق';

  @override
  String get save => 'حفظ';

  @override
  String get greetingPeace => 'السلام عليكم';

  @override
  String get todayLabel => 'اليوم';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get offlineNote => 'يعمل دون اتصال';

  @override
  String get downloadAudio => 'نزّل هذه السورة للاستماع دون اتصال';

  @override
  String get downloaded => 'تم التنزيل';

  @override
  String get downloadFailed => 'فشل التنزيل. لم يُحتفظ بأي ملف ناقص.';

  @override
  String timeRemainingMinutes(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'بعد $minutesString د';
  }

  @override
  String get openSourceLicences => 'تراخيص البرمجيات المفتوحة';

  @override
  String translationLabel(String name) {
    return 'الترجمة: $name';
  }

  @override
  String get ramadanSetting => 'نحن في رمضان';

  @override
  String get ramadanSettingHint =>
      'لا يكتشف التطبيق رمضان بعد. فعّل هذا الخيار لتطبيق تأخير العشاء في أم القرى (+30 دقيقة).';

  @override
  String get roundingNote =>
      'تُعرض الأوقات بالدقيقة: تُقرَّب أوقات البدء إلى الأعلى والشروق إلى الأسفل، فلا يظهر وقت قبل أوانه.';

  @override
  String alertsPlannedUntil(int count, String date) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'تمت جدولة $countString تنبيهاً حتى $date. فتح التطبيق يجدول الأيام التالية.';
  }

  @override
  String get alertsPermissionDenied =>
      'الإشعارات متوقفة لهذا التطبيق، لذلك لم تُجدول أي تنبيهات. فعّلها من إعدادات الهاتف.';

  @override
  String get alertsNothing =>
      'اختر أولاً الموقع والطريقة وصلاة واحدة على الأقل.';

  @override
  String get navLearn => 'تعلّم';

  @override
  String get navPrayer => 'الصلاة';

  @override
  String get navLibrary => 'مكتبتي';

  @override
  String get searchTitle => 'بحث';

  @override
  String get searchHint => 'ابحث في القرآن بالعربية أو الإنجليزية';

  @override
  String get searchSurahs => 'السور';

  @override
  String get searchVerses => 'الآيات';

  @override
  String get searchAdhkar => 'الأذكار والأدعية';

  @override
  String get searchEmpty => 'اكتب اسم سورة أو كلمة أو رقم آية مثل 2:255.';

  @override
  String get tabSurahs => 'السور';

  @override
  String get tabJuz => 'الأجزاء';

  @override
  String juzLabel(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'الجزء $numberString';
  }

  @override
  String juzStarts(String surah, int ayah) {
    final intl.NumberFormat ayahNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String ayahString = ayahNumberFormat.format(ayah);

    return 'يبدأ عند $surah، الآية $ayahString';
  }

  @override
  String get learnIntro =>
      'ستظهر هنا مسارات التعلّم بعد التحقق من مصادرها ومراجعتها. لا يُعرض شيء قبل ذلك.';

  @override
  String get learnToday => 'متاح الآن';

  @override
  String get learnTodayQuran => 'اقرأ القرآن مع الترجمات';

  @override
  String get learnTodayPrayer => 'مواقيت الصلاة والقبلة';

  @override
  String get learnSoon => 'قريباً بعد المراجعة';

  @override
  String get learnSeerah => 'سيرة النبي';

  @override
  String get learnProphets => 'قصص الأنبياء';

  @override
  String get learnSahaba => 'الصحابة';

  @override
  String get learnHadith => 'الحديث';

  @override
  String get learnSunnah => 'السنة';

  @override
  String get learnDuas => 'الأدعية والأذكار';

  @override
  String get learnPending => 'بانتظار مراجعة المصادر';

  @override
  String get libraryTitle => 'مكتبتي';

  @override
  String get libraryBookmarks => 'العلامات';

  @override
  String get libraryEmptyTitle => 'لا شيء محفوظ بعد';

  @override
  String get libraryEmptyBody =>
      'اضغط على آية أثناء القراءة لحفظها. تبقى علاماتك على هذا الجهاز.';

  @override
  String get libraryLastRead => 'حيث توقفت';

  @override
  String get dailyVerse => 'آية اليوم';

  @override
  String get dailyVerseNote => 'لم تتم مراجعة هذا الاختيار بعد.';

  @override
  String get exploreTitle2 => 'استكشف';

  @override
  String get readerSettings => 'القراءة';

  @override
  String get showTranslations => 'إظهار الترجمات';

  @override
  String get actionCopyRef => 'نسخ المرجع';

  @override
  String copiedRef(String ref) {
    return 'تم نسخ $ref';
  }

  @override
  String ayahLabel(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'الآية $numberString';
  }

  @override
  String get prayerAlertsRow => 'تنبيهات الصلاة';

  @override
  String get prayerAlertsRowHint => 'اختر النغمات والتذكيرات';

  @override
  String get readMore => 'تابع';

  @override
  String get changeLocation => 'تغيير';

  @override
  String nowPlaying(String reciter) {
    return 'يُشغَّل $reciter';
  }

  @override
  String get chooseAction => 'اختيار';

  @override
  String get storyStudyRow => 'سورة يوسف';

  @override
  String get storyStudyRowHint => 'دراسة تصميم مبنية على نص القرآن فقط';

  @override
  String get storyCoverDeck => 'من القرآن، السورة 12';

  @override
  String storyReading(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'نحو $minutesString د للقراءة';
  }

  @override
  String storyPassages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString مقاطع';
  }

  @override
  String get storyPlaceholderNote =>
      'دراسة تصميم. عناوين المقاطع مؤقتة ولا تُضاف أي معلومات تاريخية.';

  @override
  String storyPassageLabel(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'المقطع $numberString';
  }

  @override
  String storyVerses(int from, int to) {
    final intl.NumberFormat fromNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String fromString = fromNumberFormat.format(from);
    final intl.NumberFormat toNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String toString = toNumberFormat.format(to);

    return 'الآيات $fromString إلى $toString';
  }

  @override
  String get storySources => 'المصادر';

  @override
  String storySourcesBody(int surah, int from, int to, String translation) {
    final intl.NumberFormat surahNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String surahString = surahNumberFormat.format(surah);
    final intl.NumberFormat fromNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String fromString = fromNumberFormat.format(from);
    final intl.NumberFormat toNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String toString = toNumberFormat.format(to);

    return 'القرآن $surahString:$fromString إلى $toString. النص العربي: مشروع تنزيل. الترجمة: $translation. لم تُضف أي تفسيرات أو تفاصيل تاريخية.';
  }

  @override
  String get storyWhere => 'موضع هذا المقطع في السورة';

  @override
  String get storyCh1 => 'أحسن القصص';

  @override
  String get storyCh2 => 'رؤيا يرويها لأبيه';

  @override
  String get storyCh3 => 'يوسف وإخوته';

  @override
  String get learnStories => 'القصص';

  @override
  String get studyAction => 'التفسير والترجمات';

  @override
  String get studyTranslations => 'الترجمات جنباً إلى جنب';

  @override
  String studyPosition(int ayah, int total, String juz) {
    final intl.NumberFormat ayahNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String ayahString = ayahNumberFormat.format(ayah);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'الآية $ayahString من $totalString، $juz';
  }

  @override
  String get hifzTitle => 'خطة الحفظ';

  @override
  String get hifzHint => 'احفظ سورة بمقاطع يومية مع المراجعة';

  @override
  String get hifzChooseSurah => 'السورة';

  @override
  String hifzFromTo(int from, int to) {
    return 'من الآية $from إلى الآية $to';
  }

  @override
  String hifzPerDay(int count) {
    return '$count آيات في اليوم';
  }

  @override
  String get hifzStart => 'ابدأ الخطة';

  @override
  String hifzProgress(int done, int total) {
    return 'تم حفظ $done من $total مقاطع';
  }

  @override
  String get hifzNext => 'المقطع التالي';

  @override
  String get hifzOpen => 'افتحه للقراءة';

  @override
  String get hifzMarkLearned => 'تم حفظه';

  @override
  String get hifzAllDone => 'تم تعليم جميع المقاطع محفوظة.';

  @override
  String get hifzRevisionTitle => 'المراجعة';

  @override
  String get hifzRevisionNone => 'لا مراجعة مستحقة اليوم.';

  @override
  String hifzRevisionRow(String range, int gap) {
    return '$range: مراجعة بعد $gap أيام';
  }

  @override
  String get hifzDelete => 'حذف هذه الخطة';

  @override
  String get hifzNote =>
      'الخطة تقسّم الآيات وتحفظ تقويمًا على هذا الجهاز فقط. أيام المراجعة (1 و3 و7 و14 و30) اختيار تخطيطي من التطبيق، وليست حكمًا ولا وتيرة موصى بها. ولا تغني عن المعلّم.';

  @override
  String get wuduStepsTitle => 'الوضوء خطوة بخطوة';

  @override
  String get wuduStepsHint => 'تسع خطوات، لكل منها الحديث الذي تقوم عليه';

  @override
  String wuduStepOf(int n, int total) {
    return 'الخطوة $n من $total';
  }

  @override
  String wuduTimes(int count) {
    return '$count مرات';
  }

  @override
  String get wuduNext => 'الخطوة التالية';

  @override
  String get wuduPrevious => 'الخطوة السابقة';

  @override
  String get wuduHadithTitle => 'الحديث الذي تقوم عليه هذه الخطوة';

  @override
  String get wuduOverview => 'كل الخطوات';

  @override
  String get wuduNote =>
      'الترتيب وعدد المرات مأخوذان من الأحاديث المعروضة هنا فقط (وأهمها مسلم 539). الأعمال الأربعة التي تذكرها الآية (المائدة 6) معلَّمة. ولا يعطي التطبيق حكمًا آخر في الواجب والمستحب: لم يُفحص مصدر لذلك. الصور رسوم توضيحية وليست من أي مصدر. غير مراجَع.';

  @override
  String get wuduInQuran => 'مأمور به في القرآن، المائدة 6';

  @override
  String get wuduVerseTitle => 'الآية';

  @override
  String get wuduVerseCredit =>
      'سورة المائدة 6. النص العربي: مشروع تنزيل، دون تغيير. الترجمة: Saheeh International.';

  @override
  String get wuduIntentionTitle => 'النية';

  @override
  String get wuduIntentionNote =>
      'هذا الحديث عن النية عمومًا. لا يذكر التطبيق لفظًا للنية ولا كيفيتها للوضوء: لا مصدر مفتوحًا يذكر ذلك.';

  @override
  String get prayerJumuah => 'الجمعة';

  @override
  String get jumuahMubarak => 'جمعة مباركة';

  @override
  String get jumuahTitle => 'الجمعة';

  @override
  String get jumuahCardHint => 'ما يقوله القرآن والحديث عن هذا اليوم';

  @override
  String jumuahTimeTitle(String time) {
    return 'تظهر الجمعة في $time';
  }

  @override
  String get jumuahTimeNote =>
      'هذا وقت الظهر المحسوب لمكانك. مسجدك يحدد وقته: اتبعه.';

  @override
  String get jumuahChecklist => 'اليوم';

  @override
  String get jumuahChecklistNote =>
      'علاماتك الخاصة على هذا الجهاز. لا يُعدّ شيء ولا يُسجَّل شيء على أنه فات.';

  @override
  String get jumuahVerseTitle => 'سورة الجمعة 9-10';

  @override
  String get jumuahVerseCredit =>
      'النص العربي: مشروع تنزيل دون تغيير. الترجمة: Saheeh International.';

  @override
  String get jumuahNote =>
      'كل ما سبق آية أو حديث مع مصدره. لا يعطي التطبيق حكمًا في من يجب عليه الحضور ولا في صفة الصلاة. وقراءة سورة الكهف يوم الجمعة غير مذكورة: لم يوجد حديث بذلك في المجموعات التي يستعملها التطبيق. الملخصات غير مراجَعة.';

  @override
  String get namesTitle => 'أسماء الله';

  @override
  String get namesHint => 'القائمة كما يوردها حديث واحد مع درجاته';

  @override
  String namesIntro(int count) {
    return 'هذه القائمة الواردة في حديث واحد (ابن ماجه 3861)، تُعرض كاملة وبترتيبها. فيها $count اسمًا لا تسعة وتسعون: الصمد والرحيم كل منهما مرتان. ولا يختار التطبيق ما يُترك. درجات الحديث أدناه، وهي مختلفة.';
  }

  @override
  String get namesHadithTitle => 'الحديث';

  @override
  String get namesNote =>
      'حديث آخر فيه قائمة، الترمذي 3507، ضعيف عند كل من حكم عليه في المجموعة ولم يُستعمل. وفي البخاري أحاديث صحيحة تذكر العدد فقط. الترجمة: ترجمة الحديث نفسه. غير مراجَع.';

  @override
  String get zakatTitle => 'حاسبة الزكاة';

  @override
  String get zakatHint => 'ربع العشر مما حال عليه الحول، كما في الحديث';

  @override
  String get zakatIntro =>
      'حديث أبي داود 1573 يذكر شرطين: نصابًا، ومرور حول كامل عليه، ثم يجب ربع العشر (2.5%). لا أسعار في التطبيق ولا يحوّل عملات: اكتب أنت سعر غرام الفضة أو الذهب. لا يُحفظ شيء مما تكتب.';

  @override
  String get zakatMinimumLabel => 'قيمة النصاب بتلك العملة';

  @override
  String get zakatMinimumHelp =>
      'ذكر الحديث مئتي درهم من الفضة أو عشرين دينارًا من الذهب. اسأل عالمًا أو جهة موثوقة عن قيمته اليوم.';

  @override
  String get zakatWealthLabel => 'ما تملكه';

  @override
  String get zakatYearLabel => 'حال عليه الحول';

  @override
  String get zakatNeed => 'اكتب النصاب ومبلغًا واحدًا على الأقل مما تملك.';

  @override
  String get zakatBelow =>
      'هذا أقل من النصاب الذي أدخلته، فلا شيء واجب بهذا الحديث.';

  @override
  String get zakatYear => 'يقول الحديث إنه لا زكاة حتى يحول عليه الحول.';

  @override
  String zakatDue(String amount, String code) {
    return 'ربع العشر (2.5%) هو $amount $code.';
  }

  @override
  String get zakatSources => 'الحديث';

  @override
  String get zakatNote =>
      'الغرامات (85 ذهبًا و595 فضة) من الإسلام سؤال وجواب رقم 64 ومن ملخص أحكام الزكاة في إسلام ويب الذي يقول إنها تقريبية. غير مشمول: الأنعام والزروع والمعادن والحلي (يختلف العلماء) وأي الديون تُحتسب. اسأل عالمك. في صحيح البخاري 1447 ملاحظات مترجم بين أقواس تُعرض كما هي. لم تُراجع.';

  @override
  String get zakatCurrencyLabel =>
      'رمز العملة (أي عملة، مثل USD أو YER أو EUR)';

  @override
  String get zakatCurrencyHelp =>
      'ثلاثة أحرف. كل المبالغ أدناه بهذه العملة الواحدة؛ ولا يحوّل التطبيق بين العملات.';

  @override
  String get zakatItemName => 'البند، مثل نقد أو ذهب';

  @override
  String get zakatItemQuantity => 'العدد';

  @override
  String get zakatItemValue => 'قيمة الواحد';

  @override
  String get zakatAddItem => 'أضف بندًا';

  @override
  String get zakatRemoveItem => 'احذف هذا البند';

  @override
  String zakatTotal(String amount, String code) {
    return 'المجموع: $amount $code';
  }

  @override
  String get prophetsTitle => 'الأنبياء';

  @override
  String get prophetsIntro =>
      'لكل نبي، أحاديث كتاب الأنبياء من صحيح البخاري التي يرد اسمه في نصها، كاملةً مع مصدرها. ولا يكتب التطبيق قصة من عنده.';

  @override
  String prophetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أحاديث',
      one: 'حديث واحد',
    );
    return '$_temp0';
  }

  @override
  String get prophetsNote =>
      'لا يُدرج حديث إلا إذا ورد الاسم في نصه العربي والإنجليزي معًا. والأحاديث التي يُذكر فيها بلقب، كالمسيح، غير مدرجة، ولا يُضاف شيء من خارج كتاب البخاري: لم يوجد مصدر حرّ الاستعمال لسيرة كاملة أو تواريخ أو أماكن. الترجمة: ترجمة المجموعة نفسها مع ملاحظاتها بين قوسين. غير مراجَع.';

  @override
  String get storiesTitle => 'قصص الأنبياء';

  @override
  String get storiesIntro =>
      'تسعة وعشرون فصلًا من كتاب قصص الأنبياء لابن كثير، من آدم إلى سيرة النبي محمد، بكلام الكتاب نفسه.';

  @override
  String storiesMinutes(int count) {
    return 'نحو $count دقيقة';
  }

  @override
  String get storiesNote =>
      'حقوق التطبيق في هذا النص غير مؤكدة: قَبِل المالك هذه المخاطرة وسيراجعه المراجعون. النص كما هو؛ لم يُغيَّر إلا تقسيم الأسطر إلى فقرات. وهو غير مُدرَّج الدرجات وغير مراجَع.';

  @override
  String get storiesSourceTitle => 'مصدر هذا النص';

  @override
  String storiesSourceLine(String title, String author, String edition) {
    return '$title، $author. $edition.';
  }

  @override
  String get storiesClassNote =>
      'هذا سرد وليس مجموعة أحاديث. فيه آيات وأحاديث وأخبار عن الأمم السابقة، ولا يحكم الكتاب على أخباره. فلا تعدّ تفصيلًا ثابتًا لأنه مذكور هنا: وتحقق من الأحاديث التي يذكرها في شاشات الحديث.';

  @override
  String get storiesEnglishOnly =>
      'الكتاب بالإنجليزية؛ وليس للتطبيق نسخة عربية منه.';

  @override
  String storiesHadithRow(String name) {
    return 'أحاديث تذكر $name';
  }

  @override
  String get storiesHadithRowNote => 'من صحيح البخاري مع مصدرها';

  @override
  String get storiesMarkRead => 'علّمه مقروءًا';

  @override
  String get storiesMarkedRead => 'تمت قراءته';

  @override
  String storiesVerseCaption(String ref) {
    return 'القرآن $ref، كما أورده الكتاب. الترجمة: Saheeh International.';
  }

  @override
  String get sahabaTitle => 'الصحابة';

  @override
  String get sahabaIntro =>
      'قصص عن ستين صحابيًّا، ولكل صحابي الأحاديث التي تذكره: فضائله ومواقفه ووقائعه في الغزوات. وكل ذلك كاملًا مع مصدره.';

  @override
  String get sahabaStoriesTitle => 'قصص الصحابة';

  @override
  String get sahabaStoriesHint => 'ستون صحابيًّا في كتاب رجال حول الرسول';

  @override
  String get sahabaStoriesIntro =>
      'ستون صحابيًّا ومقدمة وخاتمة من كتاب رجال حول الرسول لخالد محمد خالد، بكلام الكتاب نفسه. وتظهر الآيات والأحاديث التي يوردها الكتاب بعد الفقرة التي تذكرها.';

  @override
  String get sahabaStoriesNote =>
      'حقوق التطبيق في هذا النص غير مؤكدة: يقول الملف إنه حرّ الحقوق بشرط عدم تغيير نصه، وهذا إعلان من جامعه لا من صاحب الحق؛ وقد قَبِل المالك المخاطرة وسيراجعه المراجعون. النص كما هو؛ لم يُغيَّر إلا تقسيم الأسطر إلى فقرات. وهو غير مُدرَّج الدرجات وغير مراجَع.';

  @override
  String get sahabaClassNote =>
      'هذا سرد أدبي وليس مجموعة أحاديث. يروي الوقائع والحوارات بأسلوب كاتب، ولا يذكر مصدرًا لكل تفصيل. فلا تعدّ تفصيلًا ثابتًا لأنه مذكور هنا: وتحقق من الأحاديث تحت اسم الصحابي.';

  @override
  String get sahabaHadithTitle => 'أحاديث عن كل صحابي';

  @override
  String get sahabaHadithRowNote => 'من البخاري ومسلم والترمذي مع مصدرها';

  @override
  String sahabaCounts(int virtues, int incidents) {
    return '$virtues فضائل، $incidents وقائع';
  }

  @override
  String get sahabaVirtues => 'فضائله';

  @override
  String get sahabaIncidents => 'مواقفه ووقائعه';

  @override
  String get sahabaNote =>
      'لا يُدرج حديث إلا إذا ورد اسم الصحابي في نصه العربي والإنجليزي معًا. الفضائل من كتب المناقب (البخاري 61-63، مسلم 44، الترمذي 49)، والوقائع من كتب المغازي (البخاري 64، مسلم 32). وتغيب الأحاديث التي يُذكر فيها بلقب أو كنية لا يبحث عنها التطبيق. غير مراجَع.';

  @override
  String get caliphsStoriesTitle => 'قصص الخلفاء';

  @override
  String get caliphsStoriesHint => 'أبو بكر وعمر وعثمان وعلي';

  @override
  String get caliphsStoriesIntro =>
      'خمس تراجم من كتاب «تراجم الخلفاء الراشدين»: أبو بكر وعمر وعثمان وعلي، وخامسة أضافها الكتاب هي عمر بن عبد العزيز، بنص الكتاب نفسه.';

  @override
  String get caliphsStoriesNote =>
      'حقوق التطبيق في هذا النص غير مؤكدة: صفحة حقوق الكتاب تحفظ كل الحقوق؛ وقد قبل المالك هذا الخطر وسيراجعه المراجعون. النص من القراءة الآلية لأرشيف الإنترنت للصفحات الممسوحة، فقد يحوي كلمات مقروءة خطأ وبعض الأسطر المشوشة، ويُعرض كما قُرئ. لم يُحكم على شيء منه ولم يُراجع.';

  @override
  String get caliphsClassNote =>
      'هذه ترجمة مجمّعة من مؤرخين مثل ابن كثير والطبري والسيوطي، تخلط الأحاديث بروايات لا يُحكم عليها هنا. لا تعدّ تفصيلًا ثابتًا لمجرد ذكره هنا: قارن ما يورده من أحاديث بشاشات الحديث.';

  @override
  String get womenStoriesTitle => 'نساء حول الرسول';

  @override
  String get womenStoriesHint => 'أربعة وثلاثون فصلًا، من آمنة إلى فاطمة';

  @override
  String get womenStoriesIntro =>
      'أربعة وثلاثون فصلًا من كتاب «نساء حول الرسول» لمحمد علي قطب: أمهات النبي وزوجاته وبناته ونساء أخريات من عصره، بنص الكتاب نفسه. تظهر الآيات والأحاديث التي يذكرها الكتاب بعد الفقرة التي تذكرها.';

  @override
  String get womenStoriesNote =>
      'حقوق التطبيق في هذا النص غير مؤكدة: وقد قبل المالك هذا الخطر وسيراجعه المراجعون. يُعرض النص كما هو سوى إعادة تدفق الأسطر، وتبقى حواشي الكتاب حيث وضعتها الصفحة. لم يُحكم على شيء منه ولم يُراجع.';

  @override
  String get womenClassNote =>
      'هذا سرد حديث تستخلص منه المؤلفة العبر، وليس مجموعة حديث. لا تعدّ تفصيلًا ثابتًا لمجرد ذكره هنا: قارن بأحاديث المرأة في شاشة الصحابة إن كانت فيها.';

  @override
  String get storiesStartHere => 'ابدأ من هنا';

  @override
  String get storiesNextUp => 'التالي للقراءة';

  @override
  String get storiesReadStory => 'اقرأ القصة';

  @override
  String storiesSectionCount(int count) {
    return '$count أقسام';
  }

  @override
  String get zakatTip =>
      'املأ الخطوات بالترتيب. تتحدث النتيجة في الأسفل أثناء الكتابة. لا يُحفظ شيء ولا يُرسل.';

  @override
  String get zakatCardTitle => 'العملة والنصاب';

  @override
  String get zakatStepCurrency => '١. العملة';

  @override
  String get zakatStepNisab => '٢. النصاب (الحد الأدنى)';

  @override
  String get zakatStepOwn => '٣. ما تملكه';

  @override
  String get zakatStepDebts => '٤. الديون';

  @override
  String get zakatStepYear => '٥. مرور الحول';

  @override
  String get zakatOtherCode => 'رمز عملة أخرى (3 أحرف)';

  @override
  String get zakatBasisSilver => 'الفضة · 595 غ';

  @override
  String get zakatBasisGold => 'الذهب · 85 غ';

  @override
  String get zakatBasisOwn => 'أعرف القيمة';

  @override
  String get zakatGramPriceSilver => 'سعر غرام الفضة';

  @override
  String get zakatGramPriceGold => 'سعر غرام الذهب';

  @override
  String get zakatBasisNote =>
      'ذكر الحديث مئتي درهم من الفضة أو عشرين دينارًا من الذهب: نحو 595 غرامًا و85 غرامًا (الإسلام سؤال وجواب رقم 64؛ وملخص أحكام الزكاة في إسلام ويب يقول «تقريبًا»). في النقود والمدخرات يختلف العلماء: بعضهم يعتمد الفضة وهي الأقل، وبعضهم الذهب. اتبع ما يقوله عالمك.';

  @override
  String zakatNisabIs(String grams, String price, String value, String code) {
    return 'النصاب: $grams غ × $price = $value $code';
  }

  @override
  String get zakatAddLabel => 'اضغط للإضافة';

  @override
  String get zakatPresetCash => 'نقد';

  @override
  String get zakatPresetSavings => 'مدخرات بنكية';

  @override
  String get zakatPresetGold => 'ذهب (غرامات)';

  @override
  String get zakatPresetSilver => 'فضة (غرامات)';

  @override
  String get zakatPresetTrade => 'عروض تجارة';

  @override
  String get zakatPresetShares => 'أسهم واستثمارات';

  @override
  String get zakatPresetOwed => 'ديون لك عند الناس';

  @override
  String get zakatOwnHint =>
      'للذهب أو الفضة اكتب الغرامات في «العدد» وسعر الغرام الواحد في «قيمة الواحد». الدين الذي لك يُحسب إن كان المدين قادرًا على السداد وحلّ هذا العام (إسلام ويب).';

  @override
  String get zakatDebtsLabel => 'ديون عليك تنوي سدادها هذا العام';

  @override
  String get zakatDebtsHelp =>
      'ملخص إسلام ويب يطرحها من المجموع. اتركها فارغة إن لم تكن.';

  @override
  String get zakatYearHelp =>
      'تجب الزكاة في مال مضى عليه حول قمري كامل (354 يومًا).';

  @override
  String zakatLineTotal(String value, String code) {
    return 'تملك: $value $code';
  }

  @override
  String zakatLineDebts(String value, String code) {
    return 'الديون: − $value $code';
  }

  @override
  String zakatLineNet(String value, String code) {
    return 'بعد الديون: $value $code';
  }

  @override
  String zakatLineNisab(String value, String code) {
    return 'النصاب: $value $code';
  }

  @override
  String get zakatDueLabel => 'الزكاة الواجبة (2.5%)';

  @override
  String get zakatClear => 'مسح كل شيء';

  @override
  String get storiesPrev => 'الفصل السابق';

  @override
  String get storiesNext => 'الفصل التالي';

  @override
  String get storiesSmaller => 'تصغير الخط';

  @override
  String get storiesLarger => 'تكبير الخط';

  @override
  String storiesChapterOf(int n, int total, int pct) {
    return 'الفصل $n من $total · قُرئ $pct٪';
  }

  @override
  String get storiesHubTitle => 'القصص';

  @override
  String get storiesHubIntro =>
      'أربعة كتب قصص، كلٌّ بكلام مؤلفه: الأنبياء، والصحابة، والخلفاء الأربعة، والنساء حول الرسول.';

  @override
  String storiesCollectionCount(int count) {
    return '$count فصلًا';
  }

  @override
  String get storiesExplore => 'استكشف';

  @override
  String get storiesArabicToo => 'فيه نسخة عربية';

  @override
  String get storiesListen => 'استمع';

  @override
  String get storiesStopListening => 'إيقاف';

  @override
  String get storiesNoVoice =>
      'لا يوجد على هذا الجهاز صوت لهذه اللغة. أضف صوتًا من إعدادات تحويل النص إلى كلام.';

  @override
  String get storiesListenNote => 'يُقرأ بصوت جهازك نفسه.';

  @override
  String get caliphsTimelineTitle => 'سنوات الحكم';

  @override
  String caliphsTimelineYears(int from, int to) {
    return '$from–$to هـ';
  }

  @override
  String get caliphsTimelineSource =>
      'السنوات كما وردت في عناوين الأقسام في «تاريخ الخلفاء» للسيوطي (المكتبة الشاملة، كتاب 11995). بالتقويم الهجري فقط.';

  @override
  String get pathTitle => 'مسار للمسلم الجديد';

  @override
  String get pathHint => 'عشر خطوات من الأساسيات بترتيب يناسب المبتدئ';

  @override
  String get pathIntro =>
      'خذها خطوة خطوة. كل خطوة تفتح جزءًا من التطبيق له مصادره.';

  @override
  String get pathNote =>
      'الترتيب اقتراح من التطبيق للمبتدئ وليس حكمًا شرعيًا. اسأل معلمًا تثق به عمّا لا تتأكد منه.';

  @override
  String pathProgress(int done, int total) {
    return 'تمّ $done من $total';
  }

  @override
  String get pathMarkDone => 'تم';

  @override
  String get pathUnmark => 'تمّ. اضغط للتراجع';

  @override
  String get pathOpen => 'افتح';
}
