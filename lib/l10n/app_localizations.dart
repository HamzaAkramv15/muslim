import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Muslim'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navWorship.
  ///
  /// In en, this message translates to:
  /// **'Worship'**
  String get navWorship;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get nextPrayer;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'in {hours} h {minutes} min'**
  String timeRemaining(int hours, int minutes);

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose your location'**
  String get chooseLocation;

  /// No description provided for @chooseLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Prayer times need a place. Nothing is guessed.'**
  String get chooseLocationHint;

  /// No description provided for @chooseMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose a calculation method'**
  String get chooseMethod;

  /// No description provided for @chooseMethodHint.
  ///
  /// In en, this message translates to:
  /// **'Methods differ by region. Pick the one your community follows.'**
  String get chooseMethodHint;

  /// No description provided for @methodLabel.
  ///
  /// In en, this message translates to:
  /// **'Method: {name}'**
  String methodLabel(String name);

  /// No description provided for @estimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated (high latitude)'**
  String get estimatedTime;

  /// No description provided for @unavailableTime.
  ///
  /// In en, this message translates to:
  /// **'Not available at this place and date'**
  String get unavailableTime;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading the Quran'**
  String get startReading;

  /// No description provided for @surahsTitle.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahsTitle;

  /// No description provided for @ayatCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ayat'**
  String ayatCount(int count);

  /// No description provided for @meccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get medinan;

  /// No description provided for @translatorBy.
  ///
  /// In en, this message translates to:
  /// **'Translation: {name} ({translator})'**
  String translatorBy(String name, String translator);

  /// No description provided for @bookmarkAdd.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmarkAdd;

  /// No description provided for @noteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get noteAdd;

  /// No description provided for @linkedHadith.
  ///
  /// In en, this message translates to:
  /// **'A hadith about reciting this verse'**
  String get linkedHadith;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Your note (kept on this device only)'**
  String get noteHint;

  /// No description provided for @noteSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get noteSave;

  /// No description provided for @noteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get noteCancel;

  /// No description provided for @noteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get noteDelete;

  /// No description provided for @libraryNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get libraryNotes;

  /// No description provided for @libraryNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your own notes on verses appear here. They stay on this device and are never shared.'**
  String get libraryNotesEmpty;

  /// No description provided for @bookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get bookmarkRemove;

  /// No description provided for @playAyah.
  ///
  /// In en, this message translates to:
  /// **'Play this ayah'**
  String get playAyah;

  /// No description provided for @stopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopAudio;

  /// No description provided for @audioUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Audio playback is not supported on this platform yet.'**
  String get audioUnsupported;

  /// No description provided for @audioSurahOnly.
  ///
  /// In en, this message translates to:
  /// **'This reciter has whole-surah files only, so verses are not highlighted.'**
  String get audioSurahOnly;

  /// No description provided for @worshipTitle.
  ///
  /// In en, this message translates to:
  /// **'Wudu and voluntary prayers'**
  String get worshipTitle;

  /// No description provided for @qiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qiblaTitle;

  /// No description provided for @qiblaBearing.
  ///
  /// In en, this message translates to:
  /// **'Qibla is {degrees}° from true north'**
  String qiblaBearing(String degrees);

  /// No description provided for @qiblaDistance.
  ///
  /// In en, this message translates to:
  /// **'{km} km to the Kaaba'**
  String qiblaDistance(String km);

  /// No description provided for @qiblaNoCompass.
  ///
  /// In en, this message translates to:
  /// **'No compass on this device. Use the bearing above with a map or a physical compass.'**
  String get qiblaNoCompass;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Hijri calendar'**
  String get calendarTitle;

  /// No description provided for @calendarRowHint.
  ///
  /// In en, this message translates to:
  /// **'Events, Ramadan, Eid, Hajj and fasting days'**
  String get calendarRowHint;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarThisMonth.
  ///
  /// In en, this message translates to:
  /// **'In this month'**
  String get calendarThisMonth;

  /// No description provided for @calendarNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing marked on this day.'**
  String get calendarNothing;

  /// No description provided for @calendarFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get calendarFriday;

  /// No description provided for @calendarRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get calendarRamadan;

  /// No description provided for @calendarFastingMonday.
  ///
  /// In en, this message translates to:
  /// **'Mondays: a voluntary fast the hadith names'**
  String get calendarFastingMonday;

  /// No description provided for @calendarFastingLink.
  ///
  /// In en, this message translates to:
  /// **'Fasting days and their hadith'**
  String get calendarFastingLink;

  /// No description provided for @calendarNote.
  ///
  /// In en, this message translates to:
  /// **'Dates follow the calculated Umm al-Qura calendar. Where the moon is sighted, a day can differ by one day, and the Eids depend on sighting. Each event shows how it is backed. Hadith are shown with the gradings the dataset gives; the one-line summaries are ours and have not been reviewed.'**
  String get calendarNote;

  /// No description provided for @adhkarTitle.
  ///
  /// In en, this message translates to:
  /// **'Adhkar and duas'**
  String get adhkarTitle;

  /// No description provided for @adhkarRowHint.
  ///
  /// In en, this message translates to:
  /// **'Supplications from the hadith, by time of day'**
  String get adhkarRowHint;

  /// No description provided for @adhkarFavourites.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get adhkarFavourites;

  /// No description provided for @adhkarNoFavourites.
  ///
  /// In en, this message translates to:
  /// **'Star a dhikr to find it here.'**
  String get adhkarNoFavourites;

  /// No description provided for @adhkarDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Said today'**
  String get adhkarDoneToday;

  /// No description provided for @adhkarMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as said today'**
  String get adhkarMarkDone;

  /// No description provided for @adhkarStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get adhkarStar;

  /// No description provided for @adhkarCountLine.
  ///
  /// In en, this message translates to:
  /// **'The hadith gives a count: {n}'**
  String adhkarCountLine(String n);

  /// No description provided for @adhkarOpenCounter.
  ///
  /// In en, this message translates to:
  /// **'Open the counter'**
  String get adhkarOpenCounter;

  /// No description provided for @adhkarQuranRead.
  ///
  /// In en, this message translates to:
  /// **'From the Quran (unchanged Tanzil text)'**
  String get adhkarQuranRead;

  /// No description provided for @adhkarQuranHadith.
  ///
  /// In en, this message translates to:
  /// **'The hadith that says to recite it:'**
  String get adhkarQuranHadith;

  /// No description provided for @adhkarNote.
  ///
  /// In en, this message translates to:
  /// **'Every entry is a hadith from the hadith books, shown with the gradings the dataset gives. Entries that every grading calls weak are left out. The one-line summaries are ours and have not been reviewed. A count is shown only where the hadith states it. Your stars and marks stay on this device; a new day starts fresh.'**
  String get adhkarNote;

  /// No description provided for @sunnahOfDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Dhikr of the day'**
  String get sunnahOfDayTitle;

  /// No description provided for @sunnahOfDayNote.
  ///
  /// In en, this message translates to:
  /// **'Chosen by day from the sourced adhkar. This selection has not been reviewed yet.'**
  String get sunnahOfDayNote;

  /// No description provided for @sunnahFridayTitle.
  ///
  /// In en, this message translates to:
  /// **'On Fridays'**
  String get sunnahFridayTitle;

  /// No description provided for @sunnahFridayNote.
  ///
  /// In en, this message translates to:
  /// **'Two hadith about Friday. These summaries have not been reviewed yet.'**
  String get sunnahFridayNote;

  /// No description provided for @worshipRowHint.
  ///
  /// In en, this message translates to:
  /// **'Wudu, Duha, night prayer, Witr and Istikhara'**
  String get worshipRowHint;

  /// No description provided for @worshipDifferences.
  ///
  /// In en, this message translates to:
  /// **'Where scholars differ (for example on the number of rak\'ahs or whether a prayer is required): not stated here, because no source for those differences has been opened and read yet.'**
  String get worshipDifferences;

  /// No description provided for @worshipNote.
  ///
  /// In en, this message translates to:
  /// **'Each point is a hadith from the hadith books with the gradings the dataset gives. The one-line summaries are ours and have not been reviewed.'**
  String get worshipNote;

  /// No description provided for @calendarUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get calendarUpcoming;

  /// No description provided for @calendarStatusHadith.
  ///
  /// In en, this message translates to:
  /// **'From a hadith'**
  String get calendarStatusHadith;

  /// No description provided for @calendarStatusHadithEvent.
  ///
  /// In en, this message translates to:
  /// **'Named in a hadith; the date follows the calendar'**
  String get calendarStatusHadithEvent;

  /// No description provided for @calendarStatusNone.
  ///
  /// In en, this message translates to:
  /// **'Observed by many; no source checked yet, scholars differ'**
  String get calendarStatusNone;

  /// No description provided for @calendarInMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get calendarInMonth;

  /// No description provided for @calendarLegend.
  ///
  /// In en, this message translates to:
  /// **'Filled dot: backed by a hadith. Ring: observed by many, no source checked yet.'**
  String get calendarLegend;

  /// No description provided for @audioTryInsteadNote.
  ///
  /// In en, this message translates to:
  /// **'Only for this reading. Your chosen reciter stays your default for everything else.'**
  String get audioTryInsteadNote;

  /// No description provided for @worshipHubIntro.
  ///
  /// In en, this message translates to:
  /// **'Your daily practice, sorted.'**
  String get worshipHubIntro;

  /// No description provided for @worshipSecDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get worshipSecDaily;

  /// No description provided for @worshipSecPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer and Quran'**
  String get worshipSecPrayer;

  /// No description provided for @worshipSecTime.
  ///
  /// In en, this message translates to:
  /// **'Time and fasting'**
  String get worshipSecTime;

  /// No description provided for @worshipSecQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran practice'**
  String get worshipSecQuran;

  /// No description provided for @shortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get shortcutsTitle;

  /// No description provided for @shortcutsAll.
  ///
  /// In en, this message translates to:
  /// **'All worship'**
  String get shortcutsAll;

  /// No description provided for @libraryStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get libraryStories;

  /// No description provided for @libraryStoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Surah Yusuf, from the Quran only'**
  String get libraryStoriesHint;

  /// No description provided for @librarySoon.
  ///
  /// In en, this message translates to:
  /// **'Coming after review'**
  String get librarySoon;

  /// No description provided for @quranBookmarksRow.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get quranBookmarksRow;

  /// No description provided for @calendarTabMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarTabMonth;

  /// No description provided for @calendarTabEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get calendarTabEvents;

  /// No description provided for @calendarAllEvents.
  ///
  /// In en, this message translates to:
  /// **'All events by month'**
  String get calendarAllEvents;

  /// No description provided for @calendarShowHadith.
  ///
  /// In en, this message translates to:
  /// **'Show the hadith'**
  String get calendarShowHadith;

  /// No description provided for @khatmTileHint.
  ///
  /// In en, this message translates to:
  /// **'Finish in days or by daily time'**
  String get khatmTileHint;

  /// No description provided for @hijriCalculated.
  ///
  /// In en, this message translates to:
  /// **'calculated, Umm al-Qura'**
  String get hijriCalculated;

  /// No description provided for @prayerMarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark {prayer} as prayed'**
  String prayerMarkLabel(String prayer);

  /// No description provided for @prayerMarkedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 marked'**
  String prayerMarkedCount(int count);

  /// No description provided for @prayerMarkPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private to this device. No streaks, no reminders about it.'**
  String get prayerMarkPrivate;

  /// No description provided for @prayerHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer history'**
  String get prayerHistoryTitle;

  /// No description provided for @prayerHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Days with nothing marked are simply empty. Nothing is counted against you, and there are no streaks.'**
  String get prayerHistoryHint;

  /// No description provided for @prayerHistoryDay.
  ///
  /// In en, this message translates to:
  /// **'{marked} of 5 marked'**
  String prayerHistoryDay(int marked);

  /// No description provided for @ramadanTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadanTitle;

  /// No description provided for @ramadanDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of Ramadan (calculated)'**
  String ramadanDay(int day);

  /// No description provided for @ramadanSuhoorEnds.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends'**
  String get ramadanSuhoorEnds;

  /// No description provided for @ramadanIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get ramadanIftar;

  /// No description provided for @ramadanFastedToday.
  ///
  /// In en, this message translates to:
  /// **'I fasted this day'**
  String get ramadanFastedToday;

  /// No description provided for @ramadanFastedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day marked this Ramadan} other{{count} days marked this Ramadan}}'**
  String ramadanFastedCount(int count);

  /// No description provided for @ramadanNote.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends at the Fajr time and iftar is the Maghrib time shown above, from your chosen method. Private to this device. No streaks.'**
  String get ramadanNote;

  /// No description provided for @fastingDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting days'**
  String get fastingDaysTitle;

  /// No description provided for @fastingDaysRowHint.
  ///
  /// In en, this message translates to:
  /// **'Voluntary days the hadith name'**
  String get fastingDaysRowHint;

  /// No description provided for @fastingDaysNote.
  ///
  /// In en, this message translates to:
  /// **'Each day is a hadith from the hadith books. The headings and one-line summaries are ours and have not been reviewed. Dates come from the calculated Hijri calendar and can differ by a day where the moon is sighted.'**
  String get fastingDaysNote;

  /// No description provided for @fastingNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String fastingNext(String date);

  /// No description provided for @fastingEveryMonday.
  ///
  /// In en, this message translates to:
  /// **'Every Monday'**
  String get fastingEveryMonday;

  /// No description provided for @fastingMonth.
  ///
  /// In en, this message translates to:
  /// **'During {month}'**
  String fastingMonth(String month);

  /// No description provided for @fastingDateFrom.
  ///
  /// In en, this message translates to:
  /// **'The date comes from:'**
  String get fastingDateFrom;

  /// No description provided for @fastingMonthlyNote.
  ///
  /// In en, this message translates to:
  /// **'Which three days: the hadith below name the 13th, 14th and 15th (the white days).'**
  String get fastingMonthlyNote;

  /// No description provided for @fastingPatternNote.
  ///
  /// In en, this message translates to:
  /// **'A pattern, not a date: one day fasting, the next day not.'**
  String get fastingPatternNote;

  /// No description provided for @fastingEidNote.
  ///
  /// In en, this message translates to:
  /// **'The hadith below forbids fasting on the two days of Eid. Their dates follow the calendar and the moon sighting; see the Hijri calendar.'**
  String get fastingEidNote;

  /// No description provided for @khatmModeDays.
  ///
  /// In en, this message translates to:
  /// **'By days'**
  String get khatmModeDays;

  /// No description provided for @khatmModeTime.
  ///
  /// In en, this message translates to:
  /// **'By daily time'**
  String get khatmModeTime;

  /// No description provided for @khatmMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min a day'**
  String khatmMinutes(int count);

  /// No description provided for @khatmPaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Your reading pace. Change it to match how you read.'**
  String get khatmPaceLabel;

  /// No description provided for @khatmPace.
  ///
  /// In en, this message translates to:
  /// **'{pace} ayat a minute'**
  String khatmPace(String pace);

  /// No description provided for @khatmResultDays.
  ///
  /// In en, this message translates to:
  /// **'About {days} days, around {ayat} ayat a day'**
  String khatmResultDays(int days, int ayat);

  /// No description provided for @khatmSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Spread each day\'s reading'**
  String get khatmSplitTitle;

  /// No description provided for @khatmSplitOne.
  ///
  /// In en, this message translates to:
  /// **'One sitting'**
  String get khatmSplitOne;

  /// No description provided for @khatmSplitPrayers.
  ///
  /// In en, this message translates to:
  /// **'After each prayer (app times)'**
  String get khatmSplitPrayers;

  /// No description provided for @khatmSplitCustom.
  ///
  /// In en, this message translates to:
  /// **'At times I choose'**
  String get khatmSplitCustom;

  /// No description provided for @khatmAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get khatmAddTime;

  /// No description provided for @khatmNeedPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Choose your location and method to use the prayer times.'**
  String get khatmNeedPrayerTimes;

  /// No description provided for @khatmBalance.
  ///
  /// In en, this message translates to:
  /// **'Even by length of text'**
  String get khatmBalance;

  /// No description provided for @khatmBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Each day holds about the same amount of text, not the same number of ayat.'**
  String get khatmBalanceHint;

  /// No description provided for @khatmOpenFull.
  ///
  /// In en, this message translates to:
  /// **'Open in Full Quran'**
  String get khatmOpenFull;

  /// No description provided for @khatmSittings.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sittings'**
  String get khatmSittings;

  /// No description provided for @khatmCatchUp.
  ///
  /// In en, this message translates to:
  /// **'You are on day {day}. The plan waits for you; nothing is counted as missed.'**
  String khatmCatchUp(int day);

  /// No description provided for @khatmDaysEstimate.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String khatmDaysEstimate(int days);

  /// No description provided for @khatmTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran khatma plan'**
  String get khatmTitle;

  /// No description provided for @khatmHint.
  ///
  /// In en, this message translates to:
  /// **'Split the Quran into daily readings. Choose the number of days, or how long you can read each day.'**
  String get khatmHint;

  /// No description provided for @khatmDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String khatmDays(int count);

  /// No description provided for @khatmStart.
  ///
  /// In en, this message translates to:
  /// **'Start plan'**
  String get khatmStart;

  /// No description provided for @khatmToday.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String khatmToday(int day, int total);

  /// No description provided for @khatmRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String khatmRange(String from, String to);

  /// No description provided for @khatmOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in reader'**
  String get khatmOpen;

  /// No description provided for @khatmMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get khatmMarkRead;

  /// No description provided for @khatmRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get khatmRead;

  /// No description provided for @khatmComplete.
  ///
  /// In en, this message translates to:
  /// **'Plan complete'**
  String get khatmComplete;

  /// No description provided for @khatmRestart.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get khatmRestart;

  /// No description provided for @khatmNext.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get khatmNext;

  /// No description provided for @khatmNote.
  ///
  /// In en, this message translates to:
  /// **'Just arithmetic on the real ayah counts. Stored on this device only.'**
  String get khatmNote;

  /// No description provided for @reciterSearch.
  ///
  /// In en, this message translates to:
  /// **'Search reciters'**
  String get reciterSearch;

  /// No description provided for @reciterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recitations'**
  String reciterCount(int count);

  /// No description provided for @reciterPartial.
  ///
  /// In en, this message translates to:
  /// **'{count} of 114 surahs available'**
  String reciterPartial(int count);

  /// No description provided for @audioNoSurah.
  ///
  /// In en, this message translates to:
  /// **'This reciter has no recording of this surah in the catalogue. Choose another reciter.'**
  String get audioNoSurah;

  /// No description provided for @reciterSource.
  ///
  /// In en, this message translates to:
  /// **'Recitations: mp3quran.net and Islamic Network. Recordings belong to their reciters.'**
  String get reciterSource;

  /// No description provided for @hadithTitle.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get hadithTitle;

  /// No description provided for @hadithOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get hadithOnDevice;

  /// No description provided for @hadithToDownload.
  ///
  /// In en, this message translates to:
  /// **'Download once, then read offline'**
  String get hadithToDownload;

  /// No description provided for @hadithDownload.
  ///
  /// In en, this message translates to:
  /// **'Download ({size} MB)'**
  String hadithDownload(String size);

  /// No description provided for @hadithDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get hadithDownloading;

  /// No description provided for @hadithDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed or did not pass its integrity check. Nothing was saved.'**
  String get hadithDownloadFailed;

  /// No description provided for @hadithCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hadith'**
  String hadithCount(int count);

  /// No description provided for @hadithRef.
  ///
  /// In en, this message translates to:
  /// **'{book}, hadith {number}'**
  String hadithRef(String book, String number);

  /// No description provided for @hadithGradings.
  ///
  /// In en, this message translates to:
  /// **'Gradings'**
  String get hadithGradings;

  /// No description provided for @hadithNoGrading.
  ///
  /// In en, this message translates to:
  /// **'No grading is given for this hadith in the dataset. The app does not add one.'**
  String get hadithNoGrading;

  /// No description provided for @hadithNoEnglish.
  ///
  /// In en, this message translates to:
  /// **'No English translation for this hadith in the dataset.'**
  String get hadithNoEnglish;

  /// No description provided for @hadithSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Text from the open hadith-api dataset (pinned version). It credits its sources but not each translator, so translations are shown as unreviewed. Check against a printed edition.'**
  String get hadithSourceNote;

  /// No description provided for @hadithDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove from this device'**
  String get hadithDelete;

  /// No description provided for @hadithChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String hadithChapter(int number);

  /// No description provided for @hadithNoArabic.
  ///
  /// In en, this message translates to:
  /// **'No Arabic text for this hadith in the dataset.'**
  String get hadithNoArabic;

  /// No description provided for @audioTryInstead.
  ///
  /// In en, this message translates to:
  /// **'Listen with one of these instead'**
  String get audioTryInstead;

  /// No description provided for @studyTabExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get studyTabExplanation;

  /// No description provided for @studyTabTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get studyTabTranslations;

  /// No description provided for @tafsirLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the explanation. Check your connection. Once loaded, it stays on your device.'**
  String get tafsirLoadFailed;

  /// No description provided for @tafsirNone.
  ///
  /// In en, this message translates to:
  /// **'This book has no explanation for this verse.'**
  String get tafsirNone;

  /// No description provided for @tafsirBooks.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get tafsirBooks;

  /// No description provided for @tafsirSource.
  ///
  /// In en, this message translates to:
  /// **'{name}, by {author}. From the open tafsir-api dataset, which takes it from quran.com. The rights to this text are not confirmed. Not reviewed. A book may explain a group of verses together.'**
  String tafsirSource(String name, String author);

  /// No description provided for @azanCredit.
  ///
  /// In en, this message translates to:
  /// **'Azan 1: \"The Adhan - Muslim Call to Prayer\" by Aaqib Azeez (uploaded by Atcovi), CC0, Wikimedia Commons. Azan 2: \"Azan by Mohamed Rifaat\" (Sheikh Muhammad Refaat, 1882-1950), supplied by the app owner; licence not confirmed.'**
  String get azanCredit;

  /// No description provided for @hadithCredit.
  ///
  /// In en, this message translates to:
  /// **'Hadith: the open hadith-api dataset (pinned version), which compiles Arabic texts, English translations and named gradings from al-maktaba.org, sunnah.com and others. Not reviewed by a scholar.'**
  String get hadithCredit;

  /// No description provided for @tafsirCredit.
  ///
  /// In en, this message translates to:
  /// **'Explanations (tafsir): delivered by the open tafsir-api dataset (spa5k/tafsir_api, MIT licence on its code). Al-Jalalayn comes from altafsir.com; Ibn Kathir (abridged), Maarif-ul-Quran and Al-Mukhtasar come from the Quranic Universal Library (qul.tarteel.ai); the texts are also published on quran.com, whose terms allow non-commercial use. This app is free, non-profit and non-commercial. The rights to each book\'s text are not confirmed. Not reviewed.'**
  String get tafsirCredit;

  /// No description provided for @seasonRamadan.
  ///
  /// In en, this message translates to:
  /// **'Happy Ramadan'**
  String get seasonRamadan;

  /// No description provided for @seasonEid.
  ///
  /// In en, this message translates to:
  /// **'Happy Eid'**
  String get seasonEid;

  /// No description provided for @seasonHajj.
  ///
  /// In en, this message translates to:
  /// **'Labbayk Allahumma Labbayk'**
  String get seasonHajj;

  /// No description provided for @prayerGuideSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah prayers'**
  String get prayerGuideSunnah;

  /// No description provided for @prayerGuideRecited.
  ///
  /// In en, this message translates to:
  /// **'What the Prophet ﷺ recited'**
  String get prayerGuideRecited;

  /// No description provided for @prayerGuideReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders and virtues'**
  String get prayerGuideReminders;

  /// No description provided for @prayerGuideAfter.
  ///
  /// In en, this message translates to:
  /// **'After the prayer'**
  String get prayerGuideAfter;

  /// No description provided for @prayerGuideNote.
  ///
  /// In en, this message translates to:
  /// **'Each point is a hadith from the hadith books, with its source and the scholar who graded it where the data has one. The headings are ours and have not been reviewed.'**
  String get prayerGuideNote;

  /// No description provided for @prayerGuideConfirms.
  ///
  /// In en, this message translates to:
  /// **'What confirms it:'**
  String get prayerGuideConfirms;

  /// No description provided for @prayerGuideTap.
  ///
  /// In en, this message translates to:
  /// **'About this prayer'**
  String get prayerGuideTap;

  /// No description provided for @prayerGuideMore.
  ///
  /// In en, this message translates to:
  /// **'Read the full hadith'**
  String get prayerGuideMore;

  /// No description provided for @prayerGuideLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get prayerGuideLess;

  /// No description provided for @prayerGuideNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No hadith has been selected for this part yet.'**
  String get prayerGuideNoneYet;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow phone'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @fullQuranTitle.
  ///
  /// In en, this message translates to:
  /// **'Full Quran'**
  String get fullQuranTitle;

  /// No description provided for @fullQuranHint.
  ///
  /// In en, this message translates to:
  /// **'Read from the beginning to the end without leaving the page.'**
  String get fullQuranHint;

  /// No description provided for @fullQuranContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you stopped'**
  String get fullQuranContinue;

  /// No description provided for @fullQuranEnd.
  ///
  /// In en, this message translates to:
  /// **'You have reached the end of the Quran.'**
  String get fullQuranEnd;

  /// No description provided for @fullQuranAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again from the beginning'**
  String get fullQuranAgain;

  /// No description provided for @khatmDuaPending.
  ///
  /// In en, this message translates to:
  /// **'The dua for completing the Quran will be added here once its exact wording and its source are confirmed.'**
  String get khatmDuaPending;

  /// No description provided for @fullQuranJump.
  ///
  /// In en, this message translates to:
  /// **'Go to a surah'**
  String get fullQuranJump;

  /// No description provided for @audioOnlyThisVerse.
  ///
  /// In en, this message translates to:
  /// **'Play only this verse'**
  String get audioOnlyThisVerse;

  /// No description provided for @audioFromThisVerse.
  ///
  /// In en, this message translates to:
  /// **'Play from this verse to the end of the surah'**
  String get audioFromThisVerse;

  /// No description provided for @audioPlaySurah.
  ///
  /// In en, this message translates to:
  /// **'Play the surah'**
  String get audioPlaySurah;

  /// No description provided for @audioFromStart.
  ///
  /// In en, this message translates to:
  /// **'Listen from the beginning'**
  String get audioFromStart;

  /// No description provided for @audioWholeSurahAsk.
  ///
  /// In en, this message translates to:
  /// **'Listen to all of {surah}?'**
  String audioWholeSurahAsk(String surah);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @alertsExactOff.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are off, so prayer alerts can arrive up to an hour late. Tap here and allow them.'**
  String get alertsExactOff;

  /// No description provided for @alertsOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer alerts'**
  String get alertsOfferTitle;

  /// No description provided for @alertsOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts for the five prayers? The default is five short vibrations at each prayer time, with no sound (iPhone cannot vibrate in a pattern, so it plays five short ticks instead). To change it, open Settings, then Prayer alerts, and choose Azan, a standard notification or silent for each prayer, or add a reminder before it.'**
  String get alertsOfferBody;

  /// No description provided for @alertsOfferYes.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get alertsOfferYes;

  /// No description provided for @alertsOfferLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get alertsOfferLater;

  /// No description provided for @alertsOfferDone.
  ///
  /// In en, this message translates to:
  /// **'Alerts are on with five vibrations. Change it in Settings, Prayer alerts.'**
  String get alertsOfferDone;

  /// No description provided for @soundHear.
  ///
  /// In en, this message translates to:
  /// **'Hear it'**
  String get soundHear;

  /// No description provided for @soundStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get soundStop;

  /// No description provided for @reciterHear.
  ///
  /// In en, this message translates to:
  /// **'Hear a sample'**
  String get reciterHear;

  /// No description provided for @hadithTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find by topic or feeling'**
  String get hadithTopicsTitle;

  /// No description provided for @hadithTopicsCardSub.
  ///
  /// In en, this message translates to:
  /// **'Sad, generosity, knowledge, cleanliness and more'**
  String get hadithTopicsCardSub;

  /// No description provided for @hadithTopicsHint.
  ///
  /// In en, this message translates to:
  /// **'Type a word, e.g. patience'**
  String get hadithTopicsHint;

  /// No description provided for @hadithTopicsNote.
  ///
  /// In en, this message translates to:
  /// **'Matches are found by the words in the English text, not by a scholar\'s classification. Always read the full hadith and its grading.'**
  String get hadithTopicsNote;

  /// No description provided for @hadithTopicsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try another word or topic.'**
  String get hadithTopicsNone;

  /// No description provided for @hadithTopicsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} hadith found in {books} books on this device'**
  String hadithTopicsFound(int count, int books);

  /// No description provided for @hadithTopicsMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched: {words}'**
  String hadithTopicsMatched(String words);

  /// No description provided for @hadithExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get hadithExplainTitle;

  /// No description provided for @hadithExplainGap.
  ///
  /// In en, this message translates to:
  /// **'An explanation of this hadith is not available yet. Explanations will be added only from a scholarly source that our reviewers have approved, so nothing here is written by the app. For now, read the text and its grading, and ask a trusted scholar.'**
  String get hadithExplainGap;

  /// No description provided for @contentLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language of Quran, prayers and names'**
  String get contentLanguageLabel;

  /// No description provided for @contentLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a different language here if you want, for example, English menus but Arabic names for the surahs, prayers and reciters. Alerts use this language too.'**
  String get contentLanguageHint;

  /// No description provided for @contentLanguageSame.
  ///
  /// In en, this message translates to:
  /// **'Same as the menus'**
  String get contentLanguageSame;

  /// No description provided for @reciterNoSurah.
  ///
  /// In en, this message translates to:
  /// **'This reciter has not recorded this surah. Choose another reciter in Settings.'**
  String get reciterNoSurah;

  /// No description provided for @audioToEndOfJuz.
  ///
  /// In en, this message translates to:
  /// **'Play from this verse to the end of juz {n}'**
  String audioToEndOfJuz(int n);

  /// No description provided for @transitionsSetting.
  ///
  /// In en, this message translates to:
  /// **'Animation'**
  String get transitionsSetting;

  /// No description provided for @transitionsToggle.
  ///
  /// In en, this message translates to:
  /// **'Page transitions'**
  String get transitionsToggle;

  /// No description provided for @transitionsHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to open pages and sheets instantly, everywhere.'**
  String get transitionsHint;

  /// No description provided for @stopMarkSet.
  ///
  /// In en, this message translates to:
  /// **'Mark where I stopped'**
  String get stopMarkSet;

  /// No description provided for @stopMarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove my stop sign'**
  String get stopMarkRemove;

  /// No description provided for @stopMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Stop sign placed at {ref}. Find it on the Quran page.'**
  String stopMarkDone(String ref);

  /// No description provided for @stopMarkRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Where I stopped'**
  String get stopMarkRowTitle;

  /// No description provided for @stopMarkRowSub.
  ///
  /// In en, this message translates to:
  /// **'{ref}, tap to continue'**
  String stopMarkRowSub(String ref);

  /// No description provided for @tasbihTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbih counter'**
  String get tasbihTitle;

  /// No description provided for @tasbihHint.
  ///
  /// In en, this message translates to:
  /// **'A simple counter. You choose the target.'**
  String get tasbihHint;

  /// No description provided for @tasbihTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to count'**
  String get tasbihTap;

  /// No description provided for @tasbihTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get tasbihTarget;

  /// No description provided for @tasbihNoTarget.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get tasbihNoTarget;

  /// No description provided for @tasbihReached.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get tasbihReached;

  /// No description provided for @tasbihReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get tasbihReset;

  /// No description provided for @tasbihOf.
  ///
  /// In en, this message translates to:
  /// **'of {target}'**
  String tasbihOf(int target);

  /// No description provided for @qiblaDeclinationNote.
  ///
  /// In en, this message translates to:
  /// **'Corrected for magnetic declination ({degrees} degrees) with an approximate model. It can still be off by a degree or more. Keep away from metal and electronics.'**
  String qiblaDeclinationNote(String degrees);

  /// No description provided for @qiblaMagneticWarning.
  ///
  /// In en, this message translates to:
  /// **'Compass readings are magnetic and can be off by several degrees. Keep away from metal and electronics.'**
  String get qiblaMagneticWarning;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @exploreSoon.
  ///
  /// In en, this message translates to:
  /// **'Hadith, Sunnah, stories and learning arrive in later phases. They will appear only when their sources are cleared and reviewed.'**
  String get exploreSoon;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get searchCity;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not granted. Search for a city instead.'**
  String get locationDenied;

  /// No description provided for @methodSetting.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get methodSetting;

  /// No description provided for @asrSetting.
  ///
  /// In en, this message translates to:
  /// **'Asr calculation'**
  String get asrSetting;

  /// No description provided for @asrStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi\'i, Maliki, Hanbali)'**
  String get asrStandard;

  /// No description provided for @asrHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get asrHanafi;

  /// No description provided for @methodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMwl;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'Islamic Society of North America'**
  String get methodIsna;

  /// No description provided for @methodEgyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority of Survey'**
  String get methodEgyptian;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'University of Islamic Sciences, Karachi'**
  String get methodKarachi;

  /// No description provided for @methodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Islamic Religious Council of Singapore'**
  String get methodSingapore;

  /// No description provided for @methodRussia.
  ///
  /// In en, this message translates to:
  /// **'Spiritual Administration of Muslims of Russia'**
  String get methodRussia;

  /// No description provided for @methodAuto.
  ///
  /// In en, this message translates to:
  /// **'Chosen for your region: {name}. You can change it in Settings.'**
  String methodAuto(String name);

  /// No description provided for @methodMakkah.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura, Makkah'**
  String get methodMakkah;

  /// No description provided for @ramadanIshaNote.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura adds 30 minutes to Isha in Ramadan. Switch Ramadan on in Settings.'**
  String get ramadanIshaNote;

  /// No description provided for @translationsSetting.
  ///
  /// In en, this message translates to:
  /// **'Quran translations'**
  String get translationsSetting;

  /// No description provided for @reciterSetting.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciterSetting;

  /// No description provided for @textSizeSetting.
  ///
  /// In en, this message translates to:
  /// **'Arabic text size'**
  String get textSizeSetting;

  /// No description provided for @alertsSetting.
  ///
  /// In en, this message translates to:
  /// **'Prayer alerts'**
  String get alertsSetting;

  /// No description provided for @alertStyleFiveTick.
  ///
  /// In en, this message translates to:
  /// **'Five vibrations'**
  String get alertStyleFiveTick;

  /// No description provided for @alertStyleAzan.
  ///
  /// In en, this message translates to:
  /// **'Azan 1'**
  String get alertStyleAzan;

  /// No description provided for @alertStyleAzanRefaat.
  ///
  /// In en, this message translates to:
  /// **'Azan 2 (Muhammad Refaat)'**
  String get alertStyleAzanRefaat;

  /// No description provided for @alertFiveTickToggle.
  ///
  /// In en, this message translates to:
  /// **'Five vibrations one minute before'**
  String get alertFiveTickToggle;

  /// No description provided for @alertOptionsFor.
  ///
  /// In en, this message translates to:
  /// **'Sound for {prayer}'**
  String alertOptionsFor(String prayer);

  /// No description provided for @alertStyleStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard notification'**
  String get alertStyleStandard;

  /// No description provided for @alertStyleSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get alertStyleSilent;

  /// No description provided for @alertsAutoSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved automatically.'**
  String get alertsAutoSaved;

  /// No description provided for @alertsReliability.
  ///
  /// In en, this message translates to:
  /// **'Alerts depend on the phone: battery limits or denied exact-alarm permission can delay or drop them.'**
  String get alertsReliability;

  /// No description provided for @alertsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Scheduled alerts are not supported on this platform.'**
  String get alertsUnsupported;

  /// No description provided for @alertsApplied.
  ///
  /// In en, this message translates to:
  /// **'{count} alerts scheduled'**
  String alertsApplied(int count);

  /// No description provided for @licencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources and licences'**
  String get licencesTitle;

  /// No description provided for @licencesIntro.
  ///
  /// In en, this message translates to:
  /// **'Everything religious in this app comes from a recorded source. Nothing here has been reviewed yet.'**
  String get licencesIntro;

  /// No description provided for @quranTextCredit.
  ///
  /// In en, this message translates to:
  /// **'Quran text: Tanzil Project (tanzil.net), CC BY 3.0, unmodified.'**
  String get quranTextCredit;

  /// No description provided for @translationsCredit.
  ///
  /// In en, this message translates to:
  /// **'Translations: Tanzil Project (tanzil.net), non-commercial use.'**
  String get translationsCredit;

  /// No description provided for @audioCredit.
  ///
  /// In en, this message translates to:
  /// **'Recitations: Islamic Network (alquran.cloud). Recordings belong to their reciters; used for personal and educational purposes.'**
  String get audioCredit;

  /// No description provided for @citiesCredit.
  ///
  /// In en, this message translates to:
  /// **'Cities: GeoNames (geonames.org), CC BY 4.0.'**
  String get citiesCredit;

  /// No description provided for @fontCredit.
  ///
  /// In en, this message translates to:
  /// **'Fonts: SIL Open Font License.'**
  String get fontCredit;

  /// No description provided for @statusUnreviewed.
  ///
  /// In en, this message translates to:
  /// **'Unreviewed'**
  String get statusUnreviewed;

  /// No description provided for @reportError.
  ///
  /// In en, this message translates to:
  /// **'Report an error'**
  String get reportError;

  /// No description provided for @reportErrorHint.
  ///
  /// In en, this message translates to:
  /// **'Found a mistake in a verse, translation or time? Tell the project owner with the item and what is wrong.'**
  String get reportErrorHint;

  /// No description provided for @dataError.
  ///
  /// In en, this message translates to:
  /// **'The Quran data failed its integrity check and was not loaded.'**
  String get dataError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @greetingPeace.
  ///
  /// In en, this message translates to:
  /// **'As-salamu alaykum'**
  String get greetingPeace;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @offlineNote.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get offlineNote;

  /// No description provided for @downloadAudio.
  ///
  /// In en, this message translates to:
  /// **'Download this surah for offline listening'**
  String get downloadAudio;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Nothing partial was kept.'**
  String get downloadFailed;

  /// No description provided for @timeRemainingMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {minutes} min'**
  String timeRemainingMinutes(int minutes);

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @translationLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation: {name}'**
  String translationLabel(String name);

  /// No description provided for @ramadanSetting.
  ///
  /// In en, this message translates to:
  /// **'It is Ramadan'**
  String get ramadanSetting;

  /// No description provided for @ramadanSettingHint.
  ///
  /// In en, this message translates to:
  /// **'The app does not detect Ramadan yet. Switch this on to apply Umm al-Qura\'s later Isha (+30 minutes).'**
  String get ramadanSettingHint;

  /// No description provided for @roundingNote.
  ///
  /// In en, this message translates to:
  /// **'Times are shown to the minute: start times round up and sunrise rounds down, so nothing is ever shown early.'**
  String get roundingNote;

  /// No description provided for @alertsPlannedUntil.
  ///
  /// In en, this message translates to:
  /// **'{count} alerts scheduled until {date}. Opening the app plans the next days.'**
  String alertsPlannedUntil(int count, String date);

  /// No description provided for @alertsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app, so no alerts are scheduled. Turn them on in your phone\'s settings.'**
  String get alertsPermissionDenied;

  /// No description provided for @alertsNothing.
  ///
  /// In en, this message translates to:
  /// **'Choose a location, a method and at least one prayer first.'**
  String get alertsNothing;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get navPrayer;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the Quran in Arabic or English'**
  String get searchHint;

  /// No description provided for @searchSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get searchSurahs;

  /// No description provided for @searchVerses.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get searchVerses;

  /// No description provided for @searchAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar and duas'**
  String get searchAdhkar;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a surah name, a word, or a reference such as 2:255.'**
  String get searchEmpty;

  /// No description provided for @tabSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get tabSurahs;

  /// No description provided for @tabJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get tabJuz;

  /// No description provided for @juzLabel.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}'**
  String juzLabel(int number);

  /// No description provided for @juzStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts at {surah}, ayah {ayah}'**
  String juzStarts(String surah, int ayah);

  /// No description provided for @learnIntro.
  ///
  /// In en, this message translates to:
  /// **'Learning journeys will appear here once their sources are cleared and reviewed. Nothing is shown before that.'**
  String get learnIntro;

  /// No description provided for @learnToday.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get learnToday;

  /// No description provided for @learnTodayQuran.
  ///
  /// In en, this message translates to:
  /// **'Read the Quran with translations'**
  String get learnTodayQuran;

  /// No description provided for @learnTodayPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer times and Qibla'**
  String get learnTodayPrayer;

  /// No description provided for @learnSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming after review'**
  String get learnSoon;

  /// No description provided for @learnSeerah.
  ///
  /// In en, this message translates to:
  /// **'The life of the Prophet'**
  String get learnSeerah;

  /// No description provided for @learnProphets.
  ///
  /// In en, this message translates to:
  /// **'Stories of the Prophets'**
  String get learnProphets;

  /// No description provided for @learnSahaba.
  ///
  /// In en, this message translates to:
  /// **'The Companions'**
  String get learnSahaba;

  /// No description provided for @learnHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get learnHadith;

  /// No description provided for @learnSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah'**
  String get learnSunnah;

  /// No description provided for @learnDuas.
  ///
  /// In en, this message translates to:
  /// **'Duas and adhkar'**
  String get learnDuas;

  /// No description provided for @learnPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for source review'**
  String get learnPending;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @libraryBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get libraryBookmarks;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a verse while reading to bookmark it. Your bookmarks stay on this device.'**
  String get libraryEmptyBody;

  /// No description provided for @libraryLastRead.
  ///
  /// In en, this message translates to:
  /// **'Where you stopped'**
  String get libraryLastRead;

  /// No description provided for @dailyVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day'**
  String get dailyVerse;

  /// No description provided for @dailyVerseNote.
  ///
  /// In en, this message translates to:
  /// **'This selection has not been reviewed yet.'**
  String get dailyVerseNote;

  /// No description provided for @exploreTitle2.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle2;

  /// No description provided for @readerSettings.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get readerSettings;

  /// No description provided for @showTranslations.
  ///
  /// In en, this message translates to:
  /// **'Show translations'**
  String get showTranslations;

  /// No description provided for @actionCopyRef.
  ///
  /// In en, this message translates to:
  /// **'Copy reference'**
  String get actionCopyRef;

  /// No description provided for @copiedRef.
  ///
  /// In en, this message translates to:
  /// **'Copied {ref}'**
  String copiedRef(String ref);

  /// No description provided for @ayahLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayah {number}'**
  String ayahLabel(int number);

  /// No description provided for @prayerAlertsRow.
  ///
  /// In en, this message translates to:
  /// **'Prayer alerts'**
  String get prayerAlertsRow;

  /// No description provided for @prayerAlertsRowHint.
  ///
  /// In en, this message translates to:
  /// **'Choose sounds and reminders'**
  String get prayerAlertsRowHint;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get readMore;

  /// No description provided for @changeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLocation;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing {reciter}'**
  String nowPlaying(String reciter);

  /// No description provided for @chooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get chooseAction;

  /// No description provided for @storyStudyRow.
  ///
  /// In en, this message translates to:
  /// **'Surah Yusuf'**
  String get storyStudyRow;

  /// No description provided for @storyStudyRowHint.
  ///
  /// In en, this message translates to:
  /// **'Layout study, built from the Quran text only'**
  String get storyStudyRowHint;

  /// No description provided for @storyCoverDeck.
  ///
  /// In en, this message translates to:
  /// **'From the Quran, chapter 12'**
  String get storyCoverDeck;

  /// No description provided for @storyReading.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min reading'**
  String storyReading(int minutes);

  /// No description provided for @storyPassages.
  ///
  /// In en, this message translates to:
  /// **'{count} passages'**
  String storyPassages(int count);

  /// No description provided for @storyPlaceholderNote.
  ///
  /// In en, this message translates to:
  /// **'Layout study. Passage titles are placeholders and no history is added.'**
  String get storyPlaceholderNote;

  /// No description provided for @storyPassageLabel.
  ///
  /// In en, this message translates to:
  /// **'Passage {number}'**
  String storyPassageLabel(int number);

  /// No description provided for @storyVerses.
  ///
  /// In en, this message translates to:
  /// **'Verses {from} to {to}'**
  String storyVerses(int from, int to);

  /// No description provided for @storySources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get storySources;

  /// No description provided for @storySourcesBody.
  ///
  /// In en, this message translates to:
  /// **'Quran {surah}:{from} to {to}. Arabic text: Tanzil Project. Translation: {translation}. No commentary or historical detail has been added.'**
  String storySourcesBody(int surah, int from, int to, String translation);

  /// No description provided for @storyWhere.
  ///
  /// In en, this message translates to:
  /// **'Where this passage sits in the surah'**
  String get storyWhere;

  /// No description provided for @storyCh1.
  ///
  /// In en, this message translates to:
  /// **'The best of stories'**
  String get storyCh1;

  /// No description provided for @storyCh2.
  ///
  /// In en, this message translates to:
  /// **'A dream told to a father'**
  String get storyCh2;

  /// No description provided for @storyCh3.
  ///
  /// In en, this message translates to:
  /// **'Yusuf and his brothers'**
  String get storyCh3;

  /// No description provided for @learnStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get learnStories;

  /// No description provided for @studyAction.
  ///
  /// In en, this message translates to:
  /// **'Explanation and translations'**
  String get studyAction;

  /// No description provided for @studyTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations side by side'**
  String get studyTranslations;

  /// No description provided for @studyPosition.
  ///
  /// In en, this message translates to:
  /// **'Verse {ayah} of {total}, {juz}'**
  String studyPosition(int ayah, int total, String juz);

  /// No description provided for @hifzTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorisation plan'**
  String get hifzTitle;

  /// No description provided for @hifzHint.
  ///
  /// In en, this message translates to:
  /// **'Learn a surah in daily portions, with revision'**
  String get hifzHint;

  /// No description provided for @hifzChooseSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get hifzChooseSurah;

  /// No description provided for @hifzFromTo.
  ///
  /// In en, this message translates to:
  /// **'From ayah {from} to ayah {to}'**
  String hifzFromTo(int from, int to);

  /// No description provided for @hifzPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count} ayat a day'**
  String hifzPerDay(int count);

  /// No description provided for @hifzStart.
  ///
  /// In en, this message translates to:
  /// **'Start the plan'**
  String get hifzStart;

  /// No description provided for @hifzProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} portions learned'**
  String hifzProgress(int done, int total);

  /// No description provided for @hifzNext.
  ///
  /// In en, this message translates to:
  /// **'Next portion'**
  String get hifzNext;

  /// No description provided for @hifzOpen.
  ///
  /// In en, this message translates to:
  /// **'Open it to read'**
  String get hifzOpen;

  /// No description provided for @hifzMarkLearned.
  ///
  /// In en, this message translates to:
  /// **'Mark as learned'**
  String get hifzMarkLearned;

  /// No description provided for @hifzAllDone.
  ///
  /// In en, this message translates to:
  /// **'All portions are marked as learned.'**
  String get hifzAllDone;

  /// No description provided for @hifzRevisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get hifzRevisionTitle;

  /// No description provided for @hifzRevisionNone.
  ///
  /// In en, this message translates to:
  /// **'No revision is due today.'**
  String get hifzRevisionNone;

  /// No description provided for @hifzRevisionRow.
  ///
  /// In en, this message translates to:
  /// **'{range}: revision after {gap} days'**
  String hifzRevisionRow(String range, int gap);

  /// No description provided for @hifzDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this plan'**
  String get hifzDelete;

  /// No description provided for @hifzNote.
  ///
  /// In en, this message translates to:
  /// **'The plan only divides the ayat and keeps a calendar on this device. The revision gaps (1, 3, 7, 14 and 30 days) are the app\'s own planning choice, not a ruling or a recommended pace. It does not replace a teacher.'**
  String get hifzNote;

  /// No description provided for @wuduStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wudu step by step'**
  String get wuduStepsTitle;

  /// No description provided for @wuduStepsHint.
  ///
  /// In en, this message translates to:
  /// **'Nine steps, each with the hadith behind it'**
  String get wuduStepsHint;

  /// No description provided for @wuduStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String wuduStepOf(int n, int total);

  /// No description provided for @wuduTimes.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String wuduTimes(int count);

  /// No description provided for @wuduNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get wuduNext;

  /// No description provided for @wuduPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get wuduPrevious;

  /// No description provided for @wuduHadithTitle.
  ///
  /// In en, this message translates to:
  /// **'The hadith behind this step'**
  String get wuduHadithTitle;

  /// No description provided for @wuduOverview.
  ///
  /// In en, this message translates to:
  /// **'All steps'**
  String get wuduOverview;

  /// No description provided for @wuduNote.
  ///
  /// In en, this message translates to:
  /// **'The order and the counts come only from the hadith shown here (mainly Muslim 539). The four acts that the verse of the Quran (5:6) names are marked. The app gives no other ruling on obligatory versus recommended parts: no source for it has been opened. The pictures are illustrations, not part of any source. Not reviewed.'**
  String get wuduNote;

  /// No description provided for @wuduInQuran.
  ///
  /// In en, this message translates to:
  /// **'Commanded in the Quran, 5:6'**
  String get wuduInQuran;

  /// No description provided for @wuduVerseTitle.
  ///
  /// In en, this message translates to:
  /// **'The verse'**
  String get wuduVerseTitle;

  /// No description provided for @wuduVerseCredit.
  ///
  /// In en, this message translates to:
  /// **'Surah al-Ma\'idah 5:6. Arabic: Tanzil Project, unchanged. Translation: Saheeh International.'**
  String get wuduVerseCredit;

  /// No description provided for @wuduIntentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Intention'**
  String get wuduIntentionTitle;

  /// No description provided for @wuduIntentionNote.
  ///
  /// In en, this message translates to:
  /// **'This hadith is about intentions in general. The app does not say what words to say or how to hold the intention for wudu: no source opened states that.'**
  String get wuduIntentionNote;

  /// No description provided for @prayerJumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get prayerJumuah;

  /// No description provided for @jumuahMubarak.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah Mubarak'**
  String get jumuahMubarak;

  /// No description provided for @jumuahTitle.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get jumuahTitle;

  /// No description provided for @jumuahCardHint.
  ///
  /// In en, this message translates to:
  /// **'What the Quran and hadith say about today'**
  String get jumuahCardHint;

  /// No description provided for @jumuahTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah is shown at {time}'**
  String jumuahTimeTitle(String time);

  /// No description provided for @jumuahTimeNote.
  ///
  /// In en, this message translates to:
  /// **'This is the calculated Dhuhr time for your place. Your mosque sets its own time: follow it.'**
  String get jumuahTimeNote;

  /// No description provided for @jumuahChecklist.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get jumuahChecklist;

  /// No description provided for @jumuahChecklistNote.
  ///
  /// In en, this message translates to:
  /// **'Your own ticks, kept on this device. Nothing is counted, nothing is recorded as missed.'**
  String get jumuahChecklistNote;

  /// No description provided for @jumuahVerseTitle.
  ///
  /// In en, this message translates to:
  /// **'Surat al-Jumu\'ah, 62:9-10'**
  String get jumuahVerseTitle;

  /// No description provided for @jumuahVerseCredit.
  ///
  /// In en, this message translates to:
  /// **'Arabic: Tanzil Project, unchanged. Translation: Saheeh International.'**
  String get jumuahVerseCredit;

  /// No description provided for @jumuahNote.
  ///
  /// In en, this message translates to:
  /// **'Every item above is a Quran verse or a hadith with its source. The app gives no ruling on who must attend or on the prayer\'s form. Reciting Surat al-Kahf on Friday is not included: no hadith that says so was found in the collections the app uses. The summaries are not reviewed.'**
  String get jumuahNote;

  /// No description provided for @namesTitle.
  ///
  /// In en, this message translates to:
  /// **'Names of Allah'**
  String get namesTitle;

  /// No description provided for @namesHint.
  ///
  /// In en, this message translates to:
  /// **'The list as one hadith gives it, with its gradings'**
  String get namesHint;

  /// No description provided for @namesIntro.
  ///
  /// In en, this message translates to:
  /// **'This is the list in one hadith (Ibn Majah 3861), shown whole and in its own order. It holds {count} entries, not ninety-nine: As-Samad and Ar-Rahim each appear twice. The app does not choose which to leave out. The hadith\'s gradings are below, and they differ.'**
  String namesIntro(int count);

  /// No description provided for @namesHadithTitle.
  ///
  /// In en, this message translates to:
  /// **'The hadith'**
  String get namesHadithTitle;

  /// No description provided for @namesNote.
  ///
  /// In en, this message translates to:
  /// **'Another hadith with a list, Tirmidhi 3507, is graded Daif by every grader in the dataset and is not used. Sahih hadith in Bukhari say only that Allah has ninety-nine names. English: the hadith\'s own translation. Not reviewed.'**
  String get namesNote;

  /// No description provided for @zakatTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat calculator'**
  String get zakatTitle;

  /// No description provided for @zakatHint.
  ///
  /// In en, this message translates to:
  /// **'A fortieth of what you hold for a year, as the hadith gives it'**
  String get zakatHint;

  /// No description provided for @zakatIntro.
  ///
  /// In en, this message translates to:
  /// **'Abu Dawud 1573 gives two conditions: a minimum amount (the nisab) and a full year passing on it. Then a fortieth (2.5%) is payable. The app has no prices and converts no currency: you type the price of a gram of silver or gold yourself. Nothing you type is saved.'**
  String get zakatIntro;

  /// No description provided for @zakatMinimumLabel.
  ///
  /// In en, this message translates to:
  /// **'Value of the minimum, in that currency'**
  String get zakatMinimumLabel;

  /// No description provided for @zakatMinimumHelp.
  ///
  /// In en, this message translates to:
  /// **'The hadith names 200 dirhams of silver or 20 dinars of gold. Ask your scholar or a trusted authority for its present value.'**
  String get zakatMinimumHelp;

  /// No description provided for @zakatWealthLabel.
  ///
  /// In en, this message translates to:
  /// **'What you hold'**
  String get zakatWealthLabel;

  /// No description provided for @zakatYearLabel.
  ///
  /// In en, this message translates to:
  /// **'A full year has passed on it'**
  String get zakatYearLabel;

  /// No description provided for @zakatNeed.
  ///
  /// In en, this message translates to:
  /// **'Enter the nisab and at least one amount you own.'**
  String get zakatNeed;

  /// No description provided for @zakatBelow.
  ///
  /// In en, this message translates to:
  /// **'This is below the minimum you entered, so by this hadith nothing is payable.'**
  String get zakatBelow;

  /// No description provided for @zakatYear.
  ///
  /// In en, this message translates to:
  /// **'The hadith says nothing is payable until a year passes on it.'**
  String get zakatYear;

  /// No description provided for @zakatDue.
  ///
  /// In en, this message translates to:
  /// **'A fortieth (2.5%) is {amount} {code}.'**
  String zakatDue(String amount, String code);

  /// No description provided for @zakatSources.
  ///
  /// In en, this message translates to:
  /// **'The hadith'**
  String get zakatSources;

  /// No description provided for @zakatNote.
  ///
  /// In en, this message translates to:
  /// **'The grams (85 gold, 595 silver) come from Islam Q&A answer 64 and Islamweb\'s Summary of Zakah rulings, which says they are approximate. Not covered: livestock, crops, minerals, jewellery (scholars differ) and which debts count. Ask your scholar. Bukhari 1447 includes translator notes in brackets, shown as they are. Not reviewed.'**
  String get zakatNote;

  /// No description provided for @zakatCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency code (any, for example USD, YER, EUR)'**
  String get zakatCurrencyLabel;

  /// No description provided for @zakatCurrencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Three letters. Every amount below is in this one currency; the app does not convert between currencies.'**
  String get zakatCurrencyHelp;

  /// No description provided for @zakatItemName.
  ///
  /// In en, this message translates to:
  /// **'Item, for example cash or gold'**
  String get zakatItemName;

  /// No description provided for @zakatItemQuantity.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get zakatItemQuantity;

  /// No description provided for @zakatItemValue.
  ///
  /// In en, this message translates to:
  /// **'Value of one'**
  String get zakatItemValue;

  /// No description provided for @zakatAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get zakatAddItem;

  /// No description provided for @zakatRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove this item'**
  String get zakatRemoveItem;

  /// No description provided for @zakatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total listed: {amount} {code}'**
  String zakatTotal(String amount, String code);

  /// No description provided for @prophetsTitle.
  ///
  /// In en, this message translates to:
  /// **'The Prophets'**
  String get prophetsTitle;

  /// No description provided for @prophetsIntro.
  ///
  /// In en, this message translates to:
  /// **'For each prophet, the hadith of Sahih al-Bukhari\'s Book of the Prophets whose text names him, shown whole with their source. The app writes no story of its own.'**
  String get prophetsIntro;

  /// No description provided for @prophetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hadith} other{{count} hadith}}'**
  String prophetsCount(int count);

  /// No description provided for @prophetsNote.
  ///
  /// In en, this message translates to:
  /// **'A hadith is listed only if both its English and its Arabic text contain the name. Hadith that call him by a title, such as the Messiah, are not listed, and nothing from outside Bukhari\'s book is added: no source for a full life story, dates or places was found that is free to use. English: the dataset\'s own translation, with its bracketed notes. Not reviewed.'**
  String get prophetsNote;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories of the Prophets'**
  String get storiesTitle;

  /// No description provided for @storiesIntro.
  ///
  /// In en, this message translates to:
  /// **'Twenty-nine chapters from Ibn Kathir\'s Stories of the Prophets, from Adam to the life of the Prophet Muhammad, in the book\'s own words.'**
  String get storiesIntro;

  /// No description provided for @storiesMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {count} min'**
  String storiesMinutes(int count);

  /// No description provided for @storiesNote.
  ///
  /// In en, this message translates to:
  /// **'The app\'s rights to this text are not confirmed: the owner has accepted that risk and the reviewers will check it. The text is shown unchanged; only the line breaks were re-flowed into paragraphs. It is not graded and not reviewed.'**
  String get storiesNote;

  /// No description provided for @storiesSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where this text comes from'**
  String get storiesSourceTitle;

  /// No description provided for @storiesSourceLine.
  ///
  /// In en, this message translates to:
  /// **'{title}, {author}. {edition}.'**
  String storiesSourceLine(String title, String author, String edition);

  /// No description provided for @storiesClassNote.
  ///
  /// In en, this message translates to:
  /// **'This is a retelling, not a hadith collection. It mixes Quran verses, hadith and reports taken from earlier peoples, and the book does not grade its reports. Do not treat a detail as established because it is told here: check any hadith it quotes against the hadith screens.'**
  String get storiesClassNote;

  /// No description provided for @storiesEnglishOnly.
  ///
  /// In en, this message translates to:
  /// **'The book is in English; the app has no Arabic edition of it.'**
  String get storiesEnglishOnly;

  /// No description provided for @storiesHadithRow.
  ///
  /// In en, this message translates to:
  /// **'Hadith that name {name}'**
  String storiesHadithRow(String name);

  /// No description provided for @storiesHadithRowNote.
  ///
  /// In en, this message translates to:
  /// **'From Sahih al-Bukhari, with their source'**
  String get storiesHadithRowNote;

  /// No description provided for @storiesMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get storiesMarkRead;

  /// No description provided for @storiesMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'Marked as read'**
  String get storiesMarkedRead;

  /// No description provided for @storiesVerseCaption.
  ///
  /// In en, this message translates to:
  /// **'Quran {ref}, as the book cites it. Saheeh International.'**
  String storiesVerseCaption(String ref);

  /// No description provided for @sahabaTitle.
  ///
  /// In en, this message translates to:
  /// **'The Companions'**
  String get sahabaTitle;

  /// No description provided for @sahabaIntro.
  ///
  /// In en, this message translates to:
  /// **'Stories about sixty Companions, and for each Companion the hadith that name them: their virtues, and their stands and incidents (mawaqif) in the expeditions. Everything is shown whole with its source.'**
  String get sahabaIntro;

  /// No description provided for @sahabaStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories of the Companions'**
  String get sahabaStoriesTitle;

  /// No description provided for @sahabaStoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Sixty Companions in Men Around the Messenger'**
  String get sahabaStoriesHint;

  /// No description provided for @sahabaStoriesIntro.
  ///
  /// In en, this message translates to:
  /// **'Sixty Companions, a preface and a farewell, from Khalid Muhammad Khalid\'s Men Around the Messenger, in the book\'s own words. Quran verses and hadith the book cites are shown after the paragraph that cites them.'**
  String get sahabaStoriesIntro;

  /// No description provided for @sahabaStoriesNote.
  ///
  /// In en, this message translates to:
  /// **'The app\'s rights to this text are not confirmed: the file says it is copyright-free if the text is not altered, which is the compiler\'s notice and not the rights holder\'s; the owner has accepted the risk and the reviewers will check it. The text is shown unchanged; only the line breaks were re-flowed into paragraphs. It is not graded and not reviewed.'**
  String get sahabaStoriesNote;

  /// No description provided for @sahabaClassNote.
  ///
  /// In en, this message translates to:
  /// **'This is a literary retelling, not a hadith collection. It narrates events and dialogue with a writer\'s style, and does not give a source for each detail. Do not treat a detail as established because it is told here: check the hadith under the Companion\'s name.'**
  String get sahabaClassNote;

  /// No description provided for @sahabaHadithTitle.
  ///
  /// In en, this message translates to:
  /// **'Hadith about each Companion'**
  String get sahabaHadithTitle;

  /// No description provided for @sahabaHadithRowNote.
  ///
  /// In en, this message translates to:
  /// **'From Bukhari, Muslim and Tirmidhi, with their source'**
  String get sahabaHadithRowNote;

  /// No description provided for @sahabaCounts.
  ///
  /// In en, this message translates to:
  /// **'{virtues} virtues, {incidents} incidents'**
  String sahabaCounts(int virtues, int incidents);

  /// No description provided for @sahabaVirtues.
  ///
  /// In en, this message translates to:
  /// **'Their virtues'**
  String get sahabaVirtues;

  /// No description provided for @sahabaIncidents.
  ///
  /// In en, this message translates to:
  /// **'Their stands and incidents (mawaqif)'**
  String get sahabaIncidents;

  /// No description provided for @sahabaNote.
  ///
  /// In en, this message translates to:
  /// **'A hadith is listed only if the Companion\'s name is in both its English and Arabic text. Virtues are from the books of virtues (Bukhari 61-63, Muslim 44, Tirmidhi 49); incidents are from the books of military expeditions (Bukhari 64, Muslim 32). Hadith that call someone by a title or a kunya the app does not search are missing. Not reviewed.'**
  String get sahabaNote;

  /// No description provided for @caliphsStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories of the Caliphs'**
  String get caliphsStoriesTitle;

  /// No description provided for @caliphsStoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Abu Bakr, Umar, Uthman and Ali'**
  String get caliphsStoriesHint;

  /// No description provided for @caliphsStoriesIntro.
  ///
  /// In en, this message translates to:
  /// **'Five biographies from Biographies of the Rightly-Guided Caliphs: Abu Bakr, Umar, Uthman, Ali, and a fifth the book adds, Umar ibn Abdul-Aziz, in the book\'s own words.'**
  String get caliphsStoriesIntro;

  /// No description provided for @caliphsStoriesNote.
  ///
  /// In en, this message translates to:
  /// **'The app\'s rights to this text are not confirmed: the book\'s copyright page reserves all rights; the owner has accepted the risk and the reviewers will check it. The text comes from the Internet Archive\'s automatic reading of the scanned pages, so it can contain misread words and a few garbled lines, and it is shown as read. It is not graded and not reviewed.'**
  String get caliphsStoriesNote;

  /// No description provided for @caliphsClassNote.
  ///
  /// In en, this message translates to:
  /// **'This is a compiled biography drawn from historians such as Ibn Katheer, At-Tabari and As-Suyooti. It mixes hadith with reports that are not graded here. Do not treat a detail as established because it is told here: check any hadith it quotes against the hadith screens.'**
  String get caliphsClassNote;

  /// No description provided for @womenStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Women around the Messenger'**
  String get womenStoriesTitle;

  /// No description provided for @womenStoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Thirty-four chapters, from Aaminah to Faatimah'**
  String get womenStoriesHint;

  /// No description provided for @womenStoriesIntro.
  ///
  /// In en, this message translates to:
  /// **'Thirty-four chapters from Muhammad Ali Qutb\'s Women Around the Messenger: the Prophet\'s mothers, wives, daughters and other women of his time, in the book\'s own words. Quran verses and hadith the book cites are shown after the paragraph that cites them.'**
  String get womenStoriesIntro;

  /// No description provided for @womenStoriesNote.
  ///
  /// In en, this message translates to:
  /// **'The app\'s rights to this text are not confirmed: the owner has accepted the risk and the reviewers will check it. The text is shown unchanged, apart from re-flowed lines; the book\'s footnotes stay where the page put them. It is not graded and not reviewed.'**
  String get womenStoriesNote;

  /// No description provided for @womenClassNote.
  ///
  /// In en, this message translates to:
  /// **'This is a modern retelling with lessons drawn by the author, not a hadith collection. Do not treat a detail as established because it is told here: check the hadith under the woman\'s name where the Companions screen has her.'**
  String get womenClassNote;

  /// No description provided for @storiesStartHere.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get storiesStartHere;

  /// No description provided for @storiesNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next to read'**
  String get storiesNextUp;

  /// No description provided for @storiesReadStory.
  ///
  /// In en, this message translates to:
  /// **'Read the story'**
  String get storiesReadStory;

  /// No description provided for @storiesSectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sections'**
  String storiesSectionCount(int count);

  /// No description provided for @zakatTip.
  ///
  /// In en, this message translates to:
  /// **'Fill the steps in order. The result at the bottom updates as you type. Nothing is saved or sent.'**
  String get zakatTip;

  /// No description provided for @zakatCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency and minimum'**
  String get zakatCardTitle;

  /// No description provided for @zakatStepCurrency.
  ///
  /// In en, this message translates to:
  /// **'1. Currency'**
  String get zakatStepCurrency;

  /// No description provided for @zakatStepNisab.
  ///
  /// In en, this message translates to:
  /// **'2. The nisab (the minimum)'**
  String get zakatStepNisab;

  /// No description provided for @zakatStepOwn.
  ///
  /// In en, this message translates to:
  /// **'3. What you own'**
  String get zakatStepOwn;

  /// No description provided for @zakatStepDebts.
  ///
  /// In en, this message translates to:
  /// **'4. Debts'**
  String get zakatStepDebts;

  /// No description provided for @zakatStepYear.
  ///
  /// In en, this message translates to:
  /// **'5. A full year'**
  String get zakatStepYear;

  /// No description provided for @zakatOtherCode.
  ///
  /// In en, this message translates to:
  /// **'Other currency code (3 letters)'**
  String get zakatOtherCode;

  /// No description provided for @zakatBasisSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver (595 g)'**
  String get zakatBasisSilver;

  /// No description provided for @zakatBasisGold.
  ///
  /// In en, this message translates to:
  /// **'Gold (85 g)'**
  String get zakatBasisGold;

  /// No description provided for @zakatBasisOwn.
  ///
  /// In en, this message translates to:
  /// **'I know the value'**
  String get zakatBasisOwn;

  /// No description provided for @zakatGramPriceSilver.
  ///
  /// In en, this message translates to:
  /// **'Price of 1 gram of silver'**
  String get zakatGramPriceSilver;

  /// No description provided for @zakatGramPriceGold.
  ///
  /// In en, this message translates to:
  /// **'Price of 1 gram of gold'**
  String get zakatGramPriceGold;

  /// No description provided for @zakatBasisNote.
  ///
  /// In en, this message translates to:
  /// **'The hadith names 200 dirhams of silver or 20 dinars of gold: about 595 g and 85 g (Islam Q&A answer 64; Islamweb\'s Summary of Zakah rulings says approximately). For cash and savings, scholars differ: some use silver, which is the lower amount, and some use gold. Follow what your scholar says.'**
  String get zakatBasisNote;

  /// No description provided for @zakatNisabIs.
  ///
  /// In en, this message translates to:
  /// **'Nisab: {grams} g × {price} = {value} {code}'**
  String zakatNisabIs(String grams, String price, String value, String code);

  /// No description provided for @zakatAddLabel.
  ///
  /// In en, this message translates to:
  /// **'Tap to add'**
  String get zakatAddLabel;

  /// No description provided for @zakatPresetCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get zakatPresetCash;

  /// No description provided for @zakatPresetSavings.
  ///
  /// In en, this message translates to:
  /// **'Bank savings'**
  String get zakatPresetSavings;

  /// No description provided for @zakatPresetGold.
  ///
  /// In en, this message translates to:
  /// **'Gold (grams)'**
  String get zakatPresetGold;

  /// No description provided for @zakatPresetSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver (grams)'**
  String get zakatPresetSilver;

  /// No description provided for @zakatPresetTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade goods'**
  String get zakatPresetTrade;

  /// No description provided for @zakatPresetShares.
  ///
  /// In en, this message translates to:
  /// **'Shares and investments'**
  String get zakatPresetShares;

  /// No description provided for @zakatPresetOwed.
  ///
  /// In en, this message translates to:
  /// **'Money owed to you'**
  String get zakatPresetOwed;

  /// No description provided for @zakatOwnHint.
  ///
  /// In en, this message translates to:
  /// **'For gold or silver, put the grams under How many and the price of one gram under Value of one. Money owed to you counts only if the debtor can pay and it is due this year (Islamweb).'**
  String get zakatOwnHint;

  /// No description provided for @zakatDebtsLabel.
  ///
  /// In en, this message translates to:
  /// **'Debts you owe and expect to pay this year'**
  String get zakatDebtsLabel;

  /// No description provided for @zakatDebtsHelp.
  ///
  /// In en, this message translates to:
  /// **'Islamweb\'s summary subtracts these from the total. Leave empty if none.'**
  String get zakatDebtsHelp;

  /// No description provided for @zakatYearHelp.
  ///
  /// In en, this message translates to:
  /// **'Zakat is due on wealth held for one full lunar year (354 days).'**
  String get zakatYearHelp;

  /// No description provided for @zakatLineTotal.
  ///
  /// In en, this message translates to:
  /// **'You own: {value} {code}'**
  String zakatLineTotal(String value, String code);

  /// No description provided for @zakatLineDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts: − {value} {code}'**
  String zakatLineDebts(String value, String code);

  /// No description provided for @zakatLineNet.
  ///
  /// In en, this message translates to:
  /// **'After debts: {value} {code}'**
  String zakatLineNet(String value, String code);

  /// No description provided for @zakatLineNisab.
  ///
  /// In en, this message translates to:
  /// **'Nisab: {value} {code}'**
  String zakatLineNisab(String value, String code);

  /// No description provided for @zakatDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Zakat due (2.5%)'**
  String get zakatDueLabel;

  /// No description provided for @zakatClear.
  ///
  /// In en, this message translates to:
  /// **'Clear everything'**
  String get zakatClear;

  /// No description provided for @storiesPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous chapter'**
  String get storiesPrev;

  /// No description provided for @storiesNext.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get storiesNext;

  /// No description provided for @storiesSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get storiesSmaller;

  /// No description provided for @storiesLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get storiesLarger;

  /// No description provided for @storiesChapterOf.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n} of {total} · {pct}% read'**
  String storiesChapterOf(int n, int total, int pct);

  /// No description provided for @storiesHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesHubTitle;

  /// No description provided for @storiesHubIntro.
  ///
  /// In en, this message translates to:
  /// **'Four story books, each in its author\'s own words: the prophets, the Companions, the four caliphs and the women around the Messenger.'**
  String get storiesHubIntro;

  /// No description provided for @storiesCollectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters'**
  String storiesCollectionCount(int count);

  /// No description provided for @storiesExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get storiesExplore;

  /// No description provided for @storiesArabicToo.
  ///
  /// In en, this message translates to:
  /// **'Arabic edition inside'**
  String get storiesArabicToo;

  /// No description provided for @storiesListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get storiesListen;

  /// No description provided for @storiesStopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get storiesStopListening;

  /// No description provided for @storiesNoVoice.
  ///
  /// In en, this message translates to:
  /// **'This device has no voice installed for this language. Add one in the device\'s text-to-speech settings.'**
  String get storiesNoVoice;

  /// No description provided for @storiesListenNote.
  ///
  /// In en, this message translates to:
  /// **'Read aloud by your device\'s own voice.'**
  String get storiesListenNote;

  /// No description provided for @caliphsTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Years of rule'**
  String get caliphsTimelineTitle;

  /// No description provided for @caliphsTimelineYears.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} AH'**
  String caliphsTimelineYears(int from, int to);

  /// No description provided for @caliphsTimelineSource.
  ///
  /// In en, this message translates to:
  /// **'Years as given in the section headings of As-Suyuti\'s Tarikh al-Khulafa (Shamela book 11995). Hijri years only; the book does not give both calendars.'**
  String get caliphsTimelineSource;

  /// No description provided for @pathTitle.
  ///
  /// In en, this message translates to:
  /// **'A path for new Muslims'**
  String get pathTitle;

  /// No description provided for @pathHint.
  ///
  /// In en, this message translates to:
  /// **'Ten steps from the basics, in an order that suits a beginner'**
  String get pathHint;

  /// No description provided for @pathIntro.
  ///
  /// In en, this message translates to:
  /// **'Take these one at a time. Each step opens a part of the app that has its own sources.'**
  String get pathIntro;

  /// No description provided for @pathNote.
  ///
  /// In en, this message translates to:
  /// **'The order is the app\'s suggestion for a beginner, not a ruling. Ask a teacher you trust about anything you are unsure of.'**
  String get pathNote;

  /// No description provided for @pathProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String pathProgress(int done, int total);

  /// No description provided for @pathMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get pathMarkDone;

  /// No description provided for @pathUnmark.
  ///
  /// In en, this message translates to:
  /// **'Done. Tap to undo'**
  String get pathUnmark;

  /// No description provided for @pathOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pathOpen;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
