// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Muslim';

  @override
  String get navHome => 'Home';

  @override
  String get navQuran => 'Quran';

  @override
  String get navWorship => 'Worship';

  @override
  String get navExplore => 'Explore';

  @override
  String get navProfile => 'Profile';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get nextPrayer => 'Next prayer';

  @override
  String timeRemaining(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'in $hoursString h $minutesString min';
  }

  @override
  String get chooseLocation => 'Choose your location';

  @override
  String get chooseLocationHint =>
      'Prayer times need a place. Nothing is guessed.';

  @override
  String get chooseMethod => 'Choose a calculation method';

  @override
  String get chooseMethodHint =>
      'Methods differ by region. Pick the one your community follows.';

  @override
  String methodLabel(String name) {
    return 'Method: $name';
  }

  @override
  String get estimatedTime => 'Estimated (high latitude)';

  @override
  String get unavailableTime => 'Not available at this place and date';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get startReading => 'Start reading the Quran';

  @override
  String get surahsTitle => 'Surahs';

  @override
  String ayatCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString ayat';
  }

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String translatorBy(String name, String translator) {
    return 'Translation: $name ($translator)';
  }

  @override
  String get bookmarkAdd => 'Bookmark';

  @override
  String get noteAdd => 'Add a note';

  @override
  String get linkedHadith => 'A hadith about reciting this verse';

  @override
  String get noteHint => 'Your note (kept on this device only)';

  @override
  String get noteSave => 'Save';

  @override
  String get noteCancel => 'Cancel';

  @override
  String get noteDelete => 'Delete note';

  @override
  String get libraryNotes => 'Notes';

  @override
  String get libraryNotesEmpty =>
      'Your own notes on verses appear here. They stay on this device and are never shared.';

  @override
  String get bookmarkRemove => 'Remove bookmark';

  @override
  String get playAyah => 'Play this ayah';

  @override
  String get stopAudio => 'Stop';

  @override
  String get audioUnsupported =>
      'Audio playback is not supported on this platform yet.';

  @override
  String get audioSurahOnly =>
      'This reciter has whole-surah files only, so verses are not highlighted.';

  @override
  String get worshipTitle => 'Wudu and voluntary prayers';

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String qiblaBearing(String degrees) {
    return 'Qibla is $degrees° from true north';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km to the Kaaba';
  }

  @override
  String get qiblaNoCompass =>
      'No compass on this device. Use the bearing above with a map or a physical compass.';

  @override
  String get calendarTitle => 'Hijri calendar';

  @override
  String get calendarRowHint => 'Events, Ramadan, Eid, Hajj and fasting days';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarThisMonth => 'In this month';

  @override
  String get calendarNothing => 'Nothing marked on this day.';

  @override
  String get calendarFriday => 'Friday';

  @override
  String get calendarRamadan => 'Ramadan';

  @override
  String get calendarFastingMonday =>
      'Mondays: a voluntary fast the hadith names';

  @override
  String get calendarFastingLink => 'Fasting days and their hadith';

  @override
  String get calendarNote =>
      'Dates follow the calculated Umm al-Qura calendar. Where the moon is sighted, a day can differ by one day, and the Eids depend on sighting. Each event shows how it is backed. Hadith are shown with the gradings the dataset gives; the one-line summaries are ours and have not been reviewed.';

  @override
  String get adhkarTitle => 'Adhkar and duas';

  @override
  String get adhkarRowHint => 'Supplications from the hadith, by time of day';

  @override
  String get adhkarFavourites => 'Starred';

  @override
  String get adhkarNoFavourites => 'Star a dhikr to find it here.';

  @override
  String get adhkarDoneToday => 'Said today';

  @override
  String get adhkarMarkDone => 'Mark as said today';

  @override
  String get adhkarStar => 'Star';

  @override
  String adhkarCountLine(String n) {
    return 'The hadith gives a count: $n';
  }

  @override
  String get adhkarOpenCounter => 'Open the counter';

  @override
  String get adhkarQuranRead => 'From the Quran (unchanged Tanzil text)';

  @override
  String get adhkarQuranHadith => 'The hadith that says to recite it:';

  @override
  String get adhkarNote =>
      'Every entry is a hadith from the hadith books, shown with the gradings the dataset gives. Entries that every grading calls weak are left out. The one-line summaries are ours and have not been reviewed. A count is shown only where the hadith states it. Your stars and marks stay on this device; a new day starts fresh.';

  @override
  String get sunnahOfDayTitle => 'Dhikr of the day';

  @override
  String get sunnahOfDayNote =>
      'Chosen by day from the sourced adhkar. This selection has not been reviewed yet.';

  @override
  String get sunnahFridayTitle => 'On Fridays';

  @override
  String get sunnahFridayNote =>
      'Two hadith about Friday. These summaries have not been reviewed yet.';

  @override
  String get worshipRowHint => 'Wudu, Duha, night prayer, Witr and Istikhara';

  @override
  String get worshipDifferences =>
      'Where scholars differ (for example on the number of rak\'ahs or whether a prayer is required): not stated here, because no source for those differences has been opened and read yet.';

  @override
  String get worshipNote =>
      'Each point is a hadith from the hadith books with the gradings the dataset gives. The one-line summaries are ours and have not been reviewed.';

  @override
  String get calendarUpcoming => 'Coming up';

  @override
  String get calendarStatusHadith => 'From a hadith';

  @override
  String get calendarStatusHadithEvent =>
      'Named in a hadith; the date follows the calendar';

  @override
  String get calendarStatusNone =>
      'Observed by many; no source checked yet, scholars differ';

  @override
  String get calendarInMonth => 'This month';

  @override
  String get calendarLegend =>
      'Filled dot: backed by a hadith. Ring: observed by many, no source checked yet.';

  @override
  String get audioTryInsteadNote =>
      'Only for this reading. Your chosen reciter stays your default for everything else.';

  @override
  String get worshipHubIntro => 'Your daily practice, sorted.';

  @override
  String get worshipSecDaily => 'Every day';

  @override
  String get worshipSecPrayer => 'Prayer and Quran';

  @override
  String get worshipSecTime => 'Time and fasting';

  @override
  String get worshipSecQuran => 'Quran practice';

  @override
  String get shortcutsTitle => 'Shortcuts';

  @override
  String get shortcutsAll => 'All worship';

  @override
  String get libraryStories => 'Stories';

  @override
  String get libraryStoriesHint => 'Surah Yusuf, from the Quran only';

  @override
  String get librarySoon => 'Coming after review';

  @override
  String get quranBookmarksRow => 'Bookmarks';

  @override
  String get calendarTabMonth => 'Month';

  @override
  String get calendarTabEvents => 'Events';

  @override
  String get calendarAllEvents => 'All events by month';

  @override
  String get calendarShowHadith => 'Show the hadith';

  @override
  String get khatmTileHint => 'Finish in days or by daily time';

  @override
  String get hijriCalculated => 'calculated, Umm al-Qura';

  @override
  String prayerMarkLabel(String prayer) {
    return 'Mark $prayer as prayed';
  }

  @override
  String prayerMarkedCount(int count) {
    return '$count of 5 marked';
  }

  @override
  String get prayerMarkPrivate =>
      'Private to this device. No streaks, no reminders about it.';

  @override
  String get prayerHistoryTitle => 'Prayer history';

  @override
  String get prayerHistoryHint =>
      'Days with nothing marked are simply empty. Nothing is counted against you, and there are no streaks.';

  @override
  String prayerHistoryDay(int marked) {
    return '$marked of 5 marked';
  }

  @override
  String get ramadanTitle => 'Ramadan';

  @override
  String ramadanDay(int day) {
    return 'Day $day of Ramadan (calculated)';
  }

  @override
  String get ramadanSuhoorEnds => 'Suhoor ends';

  @override
  String get ramadanIftar => 'Iftar';

  @override
  String get ramadanFastedToday => 'I fasted this day';

  @override
  String ramadanFastedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days marked this Ramadan',
      one: '1 day marked this Ramadan',
    );
    return '$_temp0';
  }

  @override
  String get ramadanNote =>
      'Suhoor ends at the Fajr time and iftar is the Maghrib time shown above, from your chosen method. Private to this device. No streaks.';

  @override
  String get fastingDaysTitle => 'Fasting days';

  @override
  String get fastingDaysRowHint => 'Voluntary days the hadith name';

  @override
  String get fastingDaysNote =>
      'Each day is a hadith from the hadith books. The headings and one-line summaries are ours and have not been reviewed. Dates come from the calculated Hijri calendar and can differ by a day where the moon is sighted.';

  @override
  String fastingNext(String date) {
    return 'Next: $date';
  }

  @override
  String get fastingEveryMonday => 'Every Monday';

  @override
  String fastingMonth(String month) {
    return 'During $month';
  }

  @override
  String get fastingDateFrom => 'The date comes from:';

  @override
  String get fastingMonthlyNote =>
      'Which three days: the hadith below name the 13th, 14th and 15th (the white days).';

  @override
  String get fastingPatternNote =>
      'A pattern, not a date: one day fasting, the next day not.';

  @override
  String get fastingEidNote =>
      'The hadith below forbids fasting on the two days of Eid. Their dates follow the calendar and the moon sighting; see the Hijri calendar.';

  @override
  String get khatmModeDays => 'By days';

  @override
  String get khatmModeTime => 'By daily time';

  @override
  String khatmMinutes(int count) {
    return '$count min a day';
  }

  @override
  String get khatmPaceLabel =>
      'Your reading pace. Change it to match how you read.';

  @override
  String khatmPace(String pace) {
    return '$pace ayat a minute';
  }

  @override
  String khatmResultDays(int days, int ayat) {
    return 'About $days days, around $ayat ayat a day';
  }

  @override
  String get khatmSplitTitle => 'Spread each day\'s reading';

  @override
  String get khatmSplitOne => 'One sitting';

  @override
  String get khatmSplitPrayers => 'After each prayer (app times)';

  @override
  String get khatmSplitCustom => 'At times I choose';

  @override
  String get khatmAddTime => 'Add a time';

  @override
  String get khatmNeedPrayerTimes =>
      'Choose your location and method to use the prayer times.';

  @override
  String get khatmBalance => 'Even by length of text';

  @override
  String get khatmBalanceHint =>
      'Each day holds about the same amount of text, not the same number of ayat.';

  @override
  String get khatmOpenFull => 'Open in Full Quran';

  @override
  String get khatmSittings => 'Today\'s sittings';

  @override
  String khatmCatchUp(int day) {
    return 'You are on day $day. The plan waits for you; nothing is counted as missed.';
  }

  @override
  String khatmDaysEstimate(int days) {
    return '$days days';
  }

  @override
  String get khatmTitle => 'Quran khatma plan';

  @override
  String get khatmHint =>
      'Split the Quran into daily readings. Choose the number of days, or how long you can read each day.';

  @override
  String khatmDays(int count) {
    return '$count days';
  }

  @override
  String get khatmStart => 'Start plan';

  @override
  String khatmToday(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String khatmRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get khatmOpen => 'Open in reader';

  @override
  String get khatmMarkRead => 'Mark as read';

  @override
  String get khatmRead => 'Read';

  @override
  String get khatmComplete => 'Plan complete';

  @override
  String get khatmRestart => 'Start over';

  @override
  String get khatmNext => 'Coming up';

  @override
  String get khatmNote =>
      'Just arithmetic on the real ayah counts. Stored on this device only.';

  @override
  String get reciterSearch => 'Search reciters';

  @override
  String reciterCount(int count) {
    return '$count recitations';
  }

  @override
  String reciterPartial(int count) {
    return '$count of 114 surahs available';
  }

  @override
  String get audioNoSurah =>
      'This reciter has no recording of this surah in the catalogue. Choose another reciter.';

  @override
  String get reciterSource =>
      'Recitations: mp3quran.net and Islamic Network. Recordings belong to their reciters.';

  @override
  String get hadithTitle => 'Hadith';

  @override
  String get hadithOnDevice => 'On this device';

  @override
  String get hadithToDownload => 'Download once, then read offline';

  @override
  String hadithDownload(String size) {
    return 'Download ($size MB)';
  }

  @override
  String get hadithDownloading => 'Downloading';

  @override
  String get hadithDownloadFailed =>
      'Download failed or did not pass its integrity check. Nothing was saved.';

  @override
  String hadithCount(int count) {
    return '$count hadith';
  }

  @override
  String hadithRef(String book, String number) {
    return '$book, hadith $number';
  }

  @override
  String get hadithGradings => 'Gradings';

  @override
  String get hadithNoGrading =>
      'No grading is given for this hadith in the dataset. The app does not add one.';

  @override
  String get hadithNoEnglish =>
      'No English translation for this hadith in the dataset.';

  @override
  String get hadithSourceNote =>
      'Text from the open hadith-api dataset (pinned version). It credits its sources but not each translator, so translations are shown as unreviewed. Check against a printed edition.';

  @override
  String get hadithDelete => 'Remove from this device';

  @override
  String hadithChapter(int number) {
    return 'Chapter $number';
  }

  @override
  String get hadithNoArabic => 'No Arabic text for this hadith in the dataset.';

  @override
  String get audioTryInstead => 'Listen with one of these instead';

  @override
  String get studyTabExplanation => 'Explanation';

  @override
  String get studyTabTranslations => 'Translations';

  @override
  String get tafsirLoadFailed =>
      'Could not load the explanation. Check your connection. Once loaded, it stays on your device.';

  @override
  String get tafsirNone => 'This book has no explanation for this verse.';

  @override
  String get tafsirBooks => 'Book';

  @override
  String tafsirSource(String name, String author) {
    return '$name, by $author. From the open tafsir-api dataset, which takes it from quran.com. The rights to this text are not confirmed. Not reviewed. A book may explain a group of verses together.';
  }

  @override
  String get azanCredit =>
      'Azan 1: \"The Adhan - Muslim Call to Prayer\" by Aaqib Azeez (uploaded by Atcovi), CC0, Wikimedia Commons. Azan 2: \"Azan by Mohamed Rifaat\" (Sheikh Muhammad Refaat, 1882-1950), supplied by the app owner; licence not confirmed.';

  @override
  String get hadithCredit =>
      'Hadith: the open hadith-api dataset (pinned version), which compiles Arabic texts, English translations and named gradings from al-maktaba.org, sunnah.com and others. Not reviewed by a scholar.';

  @override
  String get tafsirCredit =>
      'Explanations (tafsir): delivered by the open tafsir-api dataset (spa5k/tafsir_api, MIT licence on its code). Al-Jalalayn comes from altafsir.com; Ibn Kathir (abridged), Maarif-ul-Quran and Al-Mukhtasar come from the Quranic Universal Library (qul.tarteel.ai); the texts are also published on quran.com, whose terms allow non-commercial use. This app is free, non-profit and non-commercial. The rights to each book\'s text are not confirmed. Not reviewed.';

  @override
  String get seasonRamadan => 'Happy Ramadan';

  @override
  String get seasonEid => 'Happy Eid';

  @override
  String get seasonHajj => 'Labbayk Allahumma Labbayk';

  @override
  String get prayerGuideSunnah => 'Sunnah prayers';

  @override
  String get prayerGuideRecited => 'What the Prophet ﷺ recited';

  @override
  String get prayerGuideReminders => 'Reminders and virtues';

  @override
  String get prayerGuideAfter => 'After the prayer';

  @override
  String get prayerGuideNote =>
      'Each point is a hadith from the hadith books, with its source and the scholar who graded it where the data has one. The headings are ours and have not been reviewed.';

  @override
  String get prayerGuideConfirms => 'What confirms it:';

  @override
  String get prayerGuideTap => 'About this prayer';

  @override
  String get prayerGuideMore => 'Read the full hadith';

  @override
  String get prayerGuideLess => 'Show less';

  @override
  String get prayerGuideNoneYet =>
      'No hadith has been selected for this part yet.';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSystem => 'Follow phone';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get fullQuranTitle => 'Full Quran';

  @override
  String get fullQuranHint =>
      'Read from the beginning to the end without leaving the page.';

  @override
  String get fullQuranContinue => 'Continue where you stopped';

  @override
  String get fullQuranEnd => 'You have reached the end of the Quran.';

  @override
  String get fullQuranAgain => 'Start again from the beginning';

  @override
  String get khatmDuaPending =>
      'The dua for completing the Quran will be added here once its exact wording and its source are confirmed.';

  @override
  String get fullQuranJump => 'Go to a surah';

  @override
  String get audioOnlyThisVerse => 'Play only this verse';

  @override
  String get audioFromThisVerse =>
      'Play from this verse to the end of the surah';

  @override
  String get audioPlaySurah => 'Play the surah';

  @override
  String get audioFromStart => 'Listen from the beginning';

  @override
  String audioWholeSurahAsk(String surah) {
    return 'Listen to all of $surah?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get alertsExactOff =>
      'Exact alarms are off, so prayer alerts can arrive up to an hour late. Tap here and allow them.';

  @override
  String get alertsOfferTitle => 'Prayer alerts';

  @override
  String get alertsOfferBody =>
      'Turn on alerts for the five prayers? The default is five short vibrations at each prayer time, with no sound (iPhone cannot vibrate in a pattern, so it plays five short ticks instead). To change it, open Settings, then Prayer alerts, and choose Azan, a standard notification or silent for each prayer, or add a reminder before it.';

  @override
  String get alertsOfferYes => 'Turn on';

  @override
  String get alertsOfferLater => 'Not now';

  @override
  String get alertsOfferDone =>
      'Alerts are on with five vibrations. Change it in Settings, Prayer alerts.';

  @override
  String get soundHear => 'Hear it';

  @override
  String get soundStop => 'Stop';

  @override
  String get reciterHear => 'Hear a sample';

  @override
  String get hadithTopicsTitle => 'Find by topic or feeling';

  @override
  String get hadithTopicsCardSub =>
      'Sad, generosity, knowledge, cleanliness and more';

  @override
  String get hadithTopicsHint => 'Type a word, e.g. patience';

  @override
  String get hadithTopicsNote =>
      'Matches are found by the words in the English text, not by a scholar\'s classification. Always read the full hadith and its grading.';

  @override
  String get hadithTopicsNone => 'Nothing found. Try another word or topic.';

  @override
  String hadithTopicsFound(int count, int books) {
    return '$count hadith found in $books books on this device';
  }

  @override
  String hadithTopicsMatched(String words) {
    return 'Matched: $words';
  }

  @override
  String get hadithExplainTitle => 'Explanation';

  @override
  String get hadithExplainGap =>
      'An explanation of this hadith is not available yet. Explanations will be added only from a scholarly source that our reviewers have approved, so nothing here is written by the app. For now, read the text and its grading, and ask a trusted scholar.';

  @override
  String get contentLanguageLabel => 'Language of Quran, prayers and names';

  @override
  String get contentLanguageHint =>
      'Choose a different language here if you want, for example, English menus but Arabic names for the surahs, prayers and reciters. Alerts use this language too.';

  @override
  String get contentLanguageSame => 'Same as the menus';

  @override
  String get reciterNoSurah =>
      'This reciter has not recorded this surah. Choose another reciter in Settings.';

  @override
  String audioToEndOfJuz(int n) {
    return 'Play from this verse to the end of juz $n';
  }

  @override
  String get transitionsSetting => 'Animation';

  @override
  String get transitionsToggle => 'Page transitions';

  @override
  String get transitionsHint =>
      'Turn off to open pages and sheets instantly, everywhere.';

  @override
  String get stopMarkSet => 'Mark where I stopped';

  @override
  String get stopMarkRemove => 'Remove my stop sign';

  @override
  String stopMarkDone(String ref) {
    return 'Stop sign placed at $ref. Find it on the Quran page.';
  }

  @override
  String get stopMarkRowTitle => 'Where I stopped';

  @override
  String stopMarkRowSub(String ref) {
    return '$ref, tap to continue';
  }

  @override
  String get tasbihTitle => 'Tasbih counter';

  @override
  String get tasbihHint => 'A simple counter. You choose the target.';

  @override
  String get tasbihTap => 'Tap to count';

  @override
  String get tasbihTarget => 'Target';

  @override
  String get tasbihNoTarget => 'None';

  @override
  String get tasbihReached => 'Target reached';

  @override
  String get tasbihReset => 'Reset';

  @override
  String tasbihOf(int target) {
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return 'of $targetString';
  }

  @override
  String qiblaDeclinationNote(String degrees) {
    return 'Corrected for magnetic declination ($degrees degrees) with an approximate model. It can still be off by a degree or more. Keep away from metal and electronics.';
  }

  @override
  String get qiblaMagneticWarning =>
      'Compass readings are magnetic and can be off by several degrees. Keep away from metal and electronics.';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreSoon =>
      'Hadith, Sunnah, stories and learning arrive in later phases. They will appear only when their sources are cleared and reviewed.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get locationLabel => 'Location';

  @override
  String get searchCity => 'Search city';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get locationDenied =>
      'Location permission was not granted. Search for a city instead.';

  @override
  String get methodSetting => 'Calculation method';

  @override
  String get asrSetting => 'Asr calculation';

  @override
  String get asrStandard => 'Standard (Shafi\'i, Maliki, Hanbali)';

  @override
  String get asrHanafi => 'Hanafi';

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodIsna => 'Islamic Society of North America';

  @override
  String get methodEgyptian => 'Egyptian General Authority of Survey';

  @override
  String get methodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get methodSingapore => 'Islamic Religious Council of Singapore';

  @override
  String get methodRussia => 'Spiritual Administration of Muslims of Russia';

  @override
  String methodAuto(String name) {
    return 'Chosen for your region: $name. You can change it in Settings.';
  }

  @override
  String get methodMakkah => 'Umm al-Qura, Makkah';

  @override
  String get ramadanIshaNote =>
      'Umm al-Qura adds 30 minutes to Isha in Ramadan. Switch Ramadan on in Settings.';

  @override
  String get translationsSetting => 'Quran translations';

  @override
  String get reciterSetting => 'Reciter';

  @override
  String get textSizeSetting => 'Arabic text size';

  @override
  String get alertsSetting => 'Prayer alerts';

  @override
  String get alertStyleFiveTick => 'Five vibrations';

  @override
  String get alertStyleAzan => 'Azan 1';

  @override
  String get alertStyleAzanRefaat => 'Azan 2 (Muhammad Refaat)';

  @override
  String get alertFiveTickToggle => 'Five vibrations one minute before';

  @override
  String alertOptionsFor(String prayer) {
    return 'Sound for $prayer';
  }

  @override
  String get alertStyleStandard => 'Standard notification';

  @override
  String get alertStyleSilent => 'Silent';

  @override
  String get alertsAutoSaved => 'Saved automatically.';

  @override
  String get alertsReliability =>
      'Alerts depend on the phone: battery limits or denied exact-alarm permission can delay or drop them.';

  @override
  String get alertsUnsupported =>
      'Scheduled alerts are not supported on this platform.';

  @override
  String alertsApplied(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString alerts scheduled';
  }

  @override
  String get licencesTitle => 'Sources and licences';

  @override
  String get licencesIntro =>
      'Everything religious in this app comes from a recorded source. Nothing here has been reviewed yet.';

  @override
  String get quranTextCredit =>
      'Quran text: Tanzil Project (tanzil.net), CC BY 3.0, unmodified.';

  @override
  String get translationsCredit =>
      'Translations: Tanzil Project (tanzil.net), non-commercial use.';

  @override
  String get audioCredit =>
      'Recitations: Islamic Network (alquran.cloud). Recordings belong to their reciters; used for personal and educational purposes.';

  @override
  String get citiesCredit => 'Cities: GeoNames (geonames.org), CC BY 4.0.';

  @override
  String get fontCredit => 'Fonts: SIL Open Font License.';

  @override
  String get statusUnreviewed => 'Unreviewed';

  @override
  String get reportError => 'Report an error';

  @override
  String get reportErrorHint =>
      'Found a mistake in a verse, translation or time? Tell the project owner with the item and what is wrong.';

  @override
  String get dataError =>
      'The Quran data failed its integrity check and was not loaded.';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get greetingPeace => 'As-salamu alaykum';

  @override
  String get todayLabel => 'Today';

  @override
  String get noResults => 'No results';

  @override
  String get offlineNote => 'Works offline';

  @override
  String get downloadAudio => 'Download this surah for offline listening';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get downloadFailed => 'Download failed. Nothing partial was kept.';

  @override
  String timeRemainingMinutes(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'in $minutesString min';
  }

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String translationLabel(String name) {
    return 'Translation: $name';
  }

  @override
  String get ramadanSetting => 'It is Ramadan';

  @override
  String get ramadanSettingHint =>
      'The app does not detect Ramadan yet. Switch this on to apply Umm al-Qura\'s later Isha (+30 minutes).';

  @override
  String get roundingNote =>
      'Times are shown to the minute: start times round up and sunrise rounds down, so nothing is ever shown early.';

  @override
  String alertsPlannedUntil(int count, String date) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString alerts scheduled until $date. Opening the app plans the next days.';
  }

  @override
  String get alertsPermissionDenied =>
      'Notifications are off for this app, so no alerts are scheduled. Turn them on in your phone\'s settings.';

  @override
  String get alertsNothing =>
      'Choose a location, a method and at least one prayer first.';

  @override
  String get navLearn => 'Learn';

  @override
  String get navPrayer => 'Prayer';

  @override
  String get navLibrary => 'Library';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search the Quran in Arabic or English';

  @override
  String get searchSurahs => 'Surahs';

  @override
  String get searchVerses => 'Verses';

  @override
  String get searchAdhkar => 'Adhkar and duas';

  @override
  String get searchEmpty =>
      'Type a surah name, a word, or a reference such as 2:255.';

  @override
  String get tabSurahs => 'Surahs';

  @override
  String get tabJuz => 'Juz';

  @override
  String juzLabel(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Juz $numberString';
  }

  @override
  String juzStarts(String surah, int ayah) {
    final intl.NumberFormat ayahNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String ayahString = ayahNumberFormat.format(ayah);

    return 'Starts at $surah, ayah $ayahString';
  }

  @override
  String get learnIntro =>
      'Learning journeys will appear here once their sources are cleared and reviewed. Nothing is shown before that.';

  @override
  String get learnToday => 'Available now';

  @override
  String get learnTodayQuran => 'Read the Quran with translations';

  @override
  String get learnTodayPrayer => 'Prayer times and Qibla';

  @override
  String get learnSoon => 'Coming after review';

  @override
  String get learnSeerah => 'The life of the Prophet';

  @override
  String get learnProphets => 'Stories of the Prophets';

  @override
  String get learnSahaba => 'The Companions';

  @override
  String get learnHadith => 'Hadith';

  @override
  String get learnSunnah => 'Sunnah';

  @override
  String get learnDuas => 'Duas and adhkar';

  @override
  String get learnPending => 'Waiting for source review';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryBookmarks => 'Bookmarks';

  @override
  String get libraryEmptyTitle => 'Nothing saved yet';

  @override
  String get libraryEmptyBody =>
      'Tap a verse while reading to bookmark it. Your bookmarks stay on this device.';

  @override
  String get libraryLastRead => 'Where you stopped';

  @override
  String get dailyVerse => 'Verse of the day';

  @override
  String get dailyVerseNote => 'This selection has not been reviewed yet.';

  @override
  String get exploreTitle2 => 'Explore';

  @override
  String get readerSettings => 'Reading';

  @override
  String get showTranslations => 'Show translations';

  @override
  String get actionCopyRef => 'Copy reference';

  @override
  String copiedRef(String ref) {
    return 'Copied $ref';
  }

  @override
  String ayahLabel(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Ayah $numberString';
  }

  @override
  String get prayerAlertsRow => 'Prayer alerts';

  @override
  String get prayerAlertsRowHint => 'Choose sounds and reminders';

  @override
  String get readMore => 'Continue';

  @override
  String get changeLocation => 'Change';

  @override
  String nowPlaying(String reciter) {
    return 'Playing $reciter';
  }

  @override
  String get chooseAction => 'Choose';

  @override
  String get storyStudyRow => 'Surah Yusuf';

  @override
  String get storyStudyRowHint =>
      'Layout study, built from the Quran text only';

  @override
  String get storyCoverDeck => 'From the Quran, chapter 12';

  @override
  String storyReading(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'About $minutesString min reading';
  }

  @override
  String storyPassages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString passages';
  }

  @override
  String get storyPlaceholderNote =>
      'Layout study. Passage titles are placeholders and no history is added.';

  @override
  String storyPassageLabel(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Passage $numberString';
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

    return 'Verses $fromString to $toString';
  }

  @override
  String get storySources => 'Sources';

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

    return 'Quran $surahString:$fromString to $toString. Arabic text: Tanzil Project. Translation: $translation. No commentary or historical detail has been added.';
  }

  @override
  String get storyWhere => 'Where this passage sits in the surah';

  @override
  String get storyCh1 => 'The best of stories';

  @override
  String get storyCh2 => 'A dream told to a father';

  @override
  String get storyCh3 => 'Yusuf and his brothers';

  @override
  String get learnStories => 'Stories';

  @override
  String get studyAction => 'Explanation and translations';

  @override
  String get studyTranslations => 'Translations side by side';

  @override
  String studyPosition(int ayah, int total, String juz) {
    final intl.NumberFormat ayahNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String ayahString = ayahNumberFormat.format(ayah);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Verse $ayahString of $totalString, $juz';
  }

  @override
  String get hifzTitle => 'Memorisation plan';

  @override
  String get hifzHint => 'Learn a surah in daily portions, with revision';

  @override
  String get hifzChooseSurah => 'Surah';

  @override
  String hifzFromTo(int from, int to) {
    return 'From ayah $from to ayah $to';
  }

  @override
  String hifzPerDay(int count) {
    return '$count ayat a day';
  }

  @override
  String get hifzStart => 'Start the plan';

  @override
  String hifzProgress(int done, int total) {
    return '$done of $total portions learned';
  }

  @override
  String get hifzNext => 'Next portion';

  @override
  String get hifzOpen => 'Open it to read';

  @override
  String get hifzMarkLearned => 'Mark as learned';

  @override
  String get hifzAllDone => 'All portions are marked as learned.';

  @override
  String get hifzRevisionTitle => 'Revision';

  @override
  String get hifzRevisionNone => 'No revision is due today.';

  @override
  String hifzRevisionRow(String range, int gap) {
    return '$range: revision after $gap days';
  }

  @override
  String get hifzDelete => 'Delete this plan';

  @override
  String get hifzNote =>
      'The plan only divides the ayat and keeps a calendar on this device. The revision gaps (1, 3, 7, 14 and 30 days) are the app\'s own planning choice, not a ruling or a recommended pace. It does not replace a teacher.';

  @override
  String get wuduStepsTitle => 'Wudu step by step';

  @override
  String get wuduStepsHint => 'Nine steps, each with the hadith behind it';

  @override
  String wuduStepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String wuduTimes(int count) {
    return '$count times';
  }

  @override
  String get wuduNext => 'Next step';

  @override
  String get wuduPrevious => 'Previous step';

  @override
  String get wuduHadithTitle => 'The hadith behind this step';

  @override
  String get wuduOverview => 'All steps';

  @override
  String get wuduNote =>
      'The order and the counts come only from the hadith shown here (mainly Muslim 539). The four acts that the verse of the Quran (5:6) names are marked. The app gives no other ruling on obligatory versus recommended parts: no source for it has been opened. The pictures are illustrations, not part of any source. Not reviewed.';

  @override
  String get wuduInQuran => 'Commanded in the Quran, 5:6';

  @override
  String get wuduVerseTitle => 'The verse';

  @override
  String get wuduVerseCredit =>
      'Surah al-Ma\'idah 5:6. Arabic: Tanzil Project, unchanged. Translation: Saheeh International.';

  @override
  String get wuduIntentionTitle => 'Intention';

  @override
  String get wuduIntentionNote =>
      'This hadith is about intentions in general. The app does not say what words to say or how to hold the intention for wudu: no source opened states that.';

  @override
  String get prayerJumuah => 'Jumu\'ah';

  @override
  String get jumuahMubarak => 'Jumu\'ah Mubarak';

  @override
  String get jumuahTitle => 'Jumu\'ah';

  @override
  String get jumuahCardHint => 'What the Quran and hadith say about today';

  @override
  String jumuahTimeTitle(String time) {
    return 'Jumu\'ah is shown at $time';
  }

  @override
  String get jumuahTimeNote =>
      'This is the calculated Dhuhr time for your place. Your mosque sets its own time: follow it.';

  @override
  String get jumuahChecklist => 'Today';

  @override
  String get jumuahChecklistNote =>
      'Your own ticks, kept on this device. Nothing is counted, nothing is recorded as missed.';

  @override
  String get jumuahVerseTitle => 'Surat al-Jumu\'ah, 62:9-10';

  @override
  String get jumuahVerseCredit =>
      'Arabic: Tanzil Project, unchanged. Translation: Saheeh International.';

  @override
  String get jumuahNote =>
      'Every item above is a Quran verse or a hadith with its source. The app gives no ruling on who must attend or on the prayer\'s form. Reciting Surat al-Kahf on Friday is not included: no hadith that says so was found in the collections the app uses. The summaries are not reviewed.';

  @override
  String get namesTitle => 'Names of Allah';

  @override
  String get namesHint => 'The list as one hadith gives it, with its gradings';

  @override
  String namesIntro(int count) {
    return 'This is the list in one hadith (Ibn Majah 3861), shown whole and in its own order. It holds $count entries, not ninety-nine: As-Samad and Ar-Rahim each appear twice. The app does not choose which to leave out. The hadith\'s gradings are below, and they differ.';
  }

  @override
  String get namesHadithTitle => 'The hadith';

  @override
  String get namesNote =>
      'Another hadith with a list, Tirmidhi 3507, is graded Daif by every grader in the dataset and is not used. Sahih hadith in Bukhari say only that Allah has ninety-nine names. English: the hadith\'s own translation. Not reviewed.';

  @override
  String get zakatTitle => 'Zakat calculator';

  @override
  String get zakatHint =>
      'A fortieth of what you hold for a year, as the hadith gives it';

  @override
  String get zakatIntro =>
      'Abu Dawud 1573 gives two conditions: a minimum amount (the nisab) and a full year passing on it. Then a fortieth (2.5%) is payable. The app has no prices and converts no currency: you type the price of a gram of silver or gold yourself. Nothing you type is saved.';

  @override
  String get zakatMinimumLabel => 'Value of the minimum, in that currency';

  @override
  String get zakatMinimumHelp =>
      'The hadith names 200 dirhams of silver or 20 dinars of gold. Ask your scholar or a trusted authority for its present value.';

  @override
  String get zakatWealthLabel => 'What you hold';

  @override
  String get zakatYearLabel => 'A full year has passed on it';

  @override
  String get zakatNeed => 'Enter the nisab and at least one amount you own.';

  @override
  String get zakatBelow =>
      'This is below the minimum you entered, so by this hadith nothing is payable.';

  @override
  String get zakatYear =>
      'The hadith says nothing is payable until a year passes on it.';

  @override
  String zakatDue(String amount, String code) {
    return 'A fortieth (2.5%) is $amount $code.';
  }

  @override
  String get zakatSources => 'The hadith';

  @override
  String get zakatNote =>
      'The grams (85 gold, 595 silver) come from Islam Q&A answer 64 and Islamweb\'s Summary of Zakah rulings, which says they are approximate. Not covered: livestock, crops, minerals, jewellery (scholars differ) and which debts count. Ask your scholar. Bukhari 1447 includes translator notes in brackets, shown as they are. Not reviewed.';

  @override
  String get zakatCurrencyLabel =>
      'Currency code (any, for example USD, YER, EUR)';

  @override
  String get zakatCurrencyHelp =>
      'Three letters. Every amount below is in this one currency; the app does not convert between currencies.';

  @override
  String get zakatItemName => 'Item, for example cash or gold';

  @override
  String get zakatItemQuantity => 'How many';

  @override
  String get zakatItemValue => 'Value of one';

  @override
  String get zakatAddItem => 'Add an item';

  @override
  String get zakatRemoveItem => 'Remove this item';

  @override
  String zakatTotal(String amount, String code) {
    return 'Total listed: $amount $code';
  }

  @override
  String get prophetsTitle => 'The Prophets';

  @override
  String get prophetsIntro =>
      'For each prophet, the hadith of Sahih al-Bukhari\'s Book of the Prophets whose text names him, shown whole with their source. The app writes no story of its own.';

  @override
  String prophetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hadith',
      one: '1 hadith',
    );
    return '$_temp0';
  }

  @override
  String get prophetsNote =>
      'A hadith is listed only if both its English and its Arabic text contain the name. Hadith that call him by a title, such as the Messiah, are not listed, and nothing from outside Bukhari\'s book is added: no source for a full life story, dates or places was found that is free to use. English: the dataset\'s own translation, with its bracketed notes. Not reviewed.';

  @override
  String get storiesTitle => 'Stories of the Prophets';

  @override
  String get storiesIntro =>
      'Twenty-nine chapters from Ibn Kathir\'s Stories of the Prophets, from Adam to the life of the Prophet Muhammad, in the book\'s own words.';

  @override
  String storiesMinutes(int count) {
    return 'About $count min';
  }

  @override
  String get storiesNote =>
      'The app\'s rights to this text are not confirmed: the owner has accepted that risk and the reviewers will check it. The text is shown unchanged; only the line breaks were re-flowed into paragraphs. It is not graded and not reviewed.';

  @override
  String get storiesSourceTitle => 'Where this text comes from';

  @override
  String storiesSourceLine(String title, String author, String edition) {
    return '$title, $author. $edition.';
  }

  @override
  String get storiesClassNote =>
      'This is a retelling, not a hadith collection. It mixes Quran verses, hadith and reports taken from earlier peoples, and the book does not grade its reports. Do not treat a detail as established because it is told here: check any hadith it quotes against the hadith screens.';

  @override
  String get storiesEnglishOnly =>
      'The book is in English; the app has no Arabic edition of it.';

  @override
  String storiesHadithRow(String name) {
    return 'Hadith that name $name';
  }

  @override
  String get storiesHadithRowNote => 'From Sahih al-Bukhari, with their source';

  @override
  String get storiesMarkRead => 'Mark as read';

  @override
  String get storiesMarkedRead => 'Marked as read';

  @override
  String storiesVerseCaption(String ref) {
    return 'Quran $ref, as the book cites it. Saheeh International.';
  }

  @override
  String get sahabaTitle => 'The Companions';

  @override
  String get sahabaIntro =>
      'Stories about sixty Companions, and for each Companion the hadith that name them: their virtues, and their stands and incidents (mawaqif) in the expeditions. Everything is shown whole with its source.';

  @override
  String get sahabaStoriesTitle => 'Stories of the Companions';

  @override
  String get sahabaStoriesHint =>
      'Sixty Companions in Men Around the Messenger';

  @override
  String get sahabaStoriesIntro =>
      'Sixty Companions, a preface and a farewell, from Khalid Muhammad Khalid\'s Men Around the Messenger, in the book\'s own words. Quran verses and hadith the book cites are shown after the paragraph that cites them.';

  @override
  String get sahabaStoriesNote =>
      'The app\'s rights to this text are not confirmed: the file says it is copyright-free if the text is not altered, which is the compiler\'s notice and not the rights holder\'s; the owner has accepted the risk and the reviewers will check it. The text is shown unchanged; only the line breaks were re-flowed into paragraphs. It is not graded and not reviewed.';

  @override
  String get sahabaClassNote =>
      'This is a literary retelling, not a hadith collection. It narrates events and dialogue with a writer\'s style, and does not give a source for each detail. Do not treat a detail as established because it is told here: check the hadith under the Companion\'s name.';

  @override
  String get sahabaHadithTitle => 'Hadith about each Companion';

  @override
  String get sahabaHadithRowNote =>
      'From Bukhari, Muslim and Tirmidhi, with their source';

  @override
  String sahabaCounts(int virtues, int incidents) {
    return '$virtues virtues, $incidents incidents';
  }

  @override
  String get sahabaVirtues => 'Their virtues';

  @override
  String get sahabaIncidents => 'Their stands and incidents (mawaqif)';

  @override
  String get sahabaNote =>
      'A hadith is listed only if the Companion\'s name is in both its English and Arabic text. Virtues are from the books of virtues (Bukhari 61-63, Muslim 44, Tirmidhi 49); incidents are from the books of military expeditions (Bukhari 64, Muslim 32). Hadith that call someone by a title or a kunya the app does not search are missing. Not reviewed.';

  @override
  String get caliphsStoriesTitle => 'Stories of the Caliphs';

  @override
  String get caliphsStoriesHint => 'Abu Bakr, Umar, Uthman and Ali';

  @override
  String get caliphsStoriesIntro =>
      'Five biographies from Biographies of the Rightly-Guided Caliphs: Abu Bakr, Umar, Uthman, Ali, and a fifth the book adds, Umar ibn Abdul-Aziz, in the book\'s own words.';

  @override
  String get caliphsStoriesNote =>
      'The app\'s rights to this text are not confirmed: the book\'s copyright page reserves all rights; the owner has accepted the risk and the reviewers will check it. The text comes from the Internet Archive\'s automatic reading of the scanned pages, so it can contain misread words and a few garbled lines, and it is shown as read. It is not graded and not reviewed.';

  @override
  String get caliphsClassNote =>
      'This is a compiled biography drawn from historians such as Ibn Katheer, At-Tabari and As-Suyooti. It mixes hadith with reports that are not graded here. Do not treat a detail as established because it is told here: check any hadith it quotes against the hadith screens.';

  @override
  String get womenStoriesTitle => 'Women around the Messenger';

  @override
  String get womenStoriesHint =>
      'Thirty-four chapters, from Aaminah to Faatimah';

  @override
  String get womenStoriesIntro =>
      'Thirty-four chapters from Muhammad Ali Qutb\'s Women Around the Messenger: the Prophet\'s mothers, wives, daughters and other women of his time, in the book\'s own words. Quran verses and hadith the book cites are shown after the paragraph that cites them.';

  @override
  String get womenStoriesNote =>
      'The app\'s rights to this text are not confirmed: the owner has accepted the risk and the reviewers will check it. The text is shown unchanged, apart from re-flowed lines; the book\'s footnotes stay where the page put them. It is not graded and not reviewed.';

  @override
  String get womenClassNote =>
      'This is a modern retelling with lessons drawn by the author, not a hadith collection. Do not treat a detail as established because it is told here: check the hadith under the woman\'s name where the Companions screen has her.';

  @override
  String get storiesStartHere => 'Start here';

  @override
  String get storiesNextUp => 'Next to read';

  @override
  String get storiesReadStory => 'Read the story';

  @override
  String storiesSectionCount(int count) {
    return '$count sections';
  }

  @override
  String get zakatTip =>
      'Fill the steps in order. The result at the bottom updates as you type. Nothing is saved or sent.';

  @override
  String get zakatCardTitle => 'Currency and minimum';

  @override
  String get zakatStepCurrency => '1. Currency';

  @override
  String get zakatStepNisab => '2. The nisab (the minimum)';

  @override
  String get zakatStepOwn => '3. What you own';

  @override
  String get zakatStepDebts => '4. Debts';

  @override
  String get zakatStepYear => '5. A full year';

  @override
  String get zakatOtherCode => 'Other currency code (3 letters)';

  @override
  String get zakatBasisSilver => 'Silver (595 g)';

  @override
  String get zakatBasisGold => 'Gold (85 g)';

  @override
  String get zakatBasisOwn => 'I know the value';

  @override
  String get zakatGramPriceSilver => 'Price of 1 gram of silver';

  @override
  String get zakatGramPriceGold => 'Price of 1 gram of gold';

  @override
  String get zakatBasisNote =>
      'The hadith names 200 dirhams of silver or 20 dinars of gold: about 595 g and 85 g (Islam Q&A answer 64; Islamweb\'s Summary of Zakah rulings says approximately). For cash and savings, scholars differ: some use silver, which is the lower amount, and some use gold. Follow what your scholar says.';

  @override
  String zakatNisabIs(String grams, String price, String value, String code) {
    return 'Nisab: $grams g × $price = $value $code';
  }

  @override
  String get zakatAddLabel => 'Tap to add';

  @override
  String get zakatPresetCash => 'Cash';

  @override
  String get zakatPresetSavings => 'Bank savings';

  @override
  String get zakatPresetGold => 'Gold (grams)';

  @override
  String get zakatPresetSilver => 'Silver (grams)';

  @override
  String get zakatPresetTrade => 'Trade goods';

  @override
  String get zakatPresetShares => 'Shares and investments';

  @override
  String get zakatPresetOwed => 'Money owed to you';

  @override
  String get zakatOwnHint =>
      'For gold or silver, put the grams under How many and the price of one gram under Value of one. Money owed to you counts only if the debtor can pay and it is due this year (Islamweb).';

  @override
  String get zakatDebtsLabel => 'Debts you owe and expect to pay this year';

  @override
  String get zakatDebtsHelp =>
      'Islamweb\'s summary subtracts these from the total. Leave empty if none.';

  @override
  String get zakatYearHelp =>
      'Zakat is due on wealth held for one full lunar year (354 days).';

  @override
  String zakatLineTotal(String value, String code) {
    return 'You own: $value $code';
  }

  @override
  String zakatLineDebts(String value, String code) {
    return 'Debts: − $value $code';
  }

  @override
  String zakatLineNet(String value, String code) {
    return 'After debts: $value $code';
  }

  @override
  String zakatLineNisab(String value, String code) {
    return 'Nisab: $value $code';
  }

  @override
  String get zakatDueLabel => 'Zakat due (2.5%)';

  @override
  String get zakatClear => 'Clear everything';

  @override
  String get storiesPrev => 'Previous chapter';

  @override
  String get storiesNext => 'Next chapter';

  @override
  String get storiesSmaller => 'Smaller text';

  @override
  String get storiesLarger => 'Larger text';

  @override
  String storiesChapterOf(int n, int total, int pct) {
    return 'Chapter $n of $total · $pct% read';
  }

  @override
  String get storiesHubTitle => 'Stories';

  @override
  String get storiesHubIntro =>
      'Four story books, each in its author\'s own words: the prophets, the Companions, the four caliphs and the women around the Messenger.';

  @override
  String storiesCollectionCount(int count) {
    return '$count chapters';
  }

  @override
  String get storiesExplore => 'Explore';

  @override
  String get storiesArabicToo => 'Arabic edition inside';

  @override
  String get storiesListen => 'Listen';

  @override
  String get storiesStopListening => 'Stop';

  @override
  String get storiesNoVoice =>
      'This device has no voice installed for this language. Add one in the device\'s text-to-speech settings.';

  @override
  String get storiesListenNote => 'Read aloud by your device\'s own voice.';

  @override
  String get caliphsTimelineTitle => 'Years of rule';

  @override
  String caliphsTimelineYears(int from, int to) {
    return '$from–$to AH';
  }

  @override
  String get caliphsTimelineSource =>
      'Years as given in the section headings of As-Suyuti\'s Tarikh al-Khulafa (Shamela book 11995). Hijri years only; the book does not give both calendars.';

  @override
  String get pathTitle => 'A path for new Muslims';

  @override
  String get pathHint =>
      'Ten steps from the basics, in an order that suits a beginner';

  @override
  String get pathIntro =>
      'Take these one at a time. Each step opens a part of the app that has its own sources.';

  @override
  String get pathNote =>
      'The order is the app\'s suggestion for a beginner, not a ruling. Ask a teacher you trust about anything you are unsure of.';

  @override
  String pathProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get pathMarkDone => 'Mark done';

  @override
  String get pathUnmark => 'Done. Tap to undo';

  @override
  String get pathOpen => 'Open';
}
