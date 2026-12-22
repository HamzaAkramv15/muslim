import 'package:intl/intl.dart' show DateFormat;

import 'dart:ui' show Locale;

import 'package:material_ui/material_ui.dart'
    show BuildContext, InheritedWidget, Localizations, MediaQuery;

import '../features/notifications/alert_planner.dart';
import '../features/quran/surah_info.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';

String prayerLabel(AppLocalizations l, Prayer p) => switch (p) {
  Prayer.fajr => l.prayerFajr,
  Prayer.sunrise => l.prayerSunrise,
  Prayer.dhuhr => l.prayerDhuhr,
  Prayer.asr => l.prayerAsr,
  Prayer.maghrib => l.prayerMaghrib,
  Prayer.isha => l.prayerIsha,
};

/// On a Friday (in the place's own time) the midday prayer is Jumu'ah.
String prayerLabelOn(AppLocalizations l, Prayer p, DateTime? local) =>
    p == Prayer.dhuhr && local?.weekday == DateTime.friday
    ? l.prayerJumuah
    : prayerLabel(l, p);

String methodName(AppLocalizations l, String id) => switch (id) {
  'mwl' => l.methodMwl,
  'isna' => l.methodIsna,
  'egyptian' => l.methodEgyptian,
  'karachi' => l.methodKarachi,
  'makkah' => l.methodMakkah,
  'singapore' => l.methodSingapore,
  'russia' => l.methodRussia,
  _ => id,
};

String alertStyleLabel(AppLocalizations l, AlertStyle s) => switch (s) {
  AlertStyle.fiveTick => l.alertStyleFiveTick,
  AlertStyle.azan => l.alertStyleAzan,
  AlertStyle.azanRefaat => l.alertStyleAzanRefaat,
  AlertStyle.standard => l.alertStyleStandard,
  AlertStyle.silent => l.alertStyleSilent,
};

/// Right-to-left scripts among the bundled translations.
bool isRtlLanguage(String code) =>
    const {'ar', 'ur', 'fa', 'he'}.contains(code);

/// Wraps text in Unicode isolates so an English name inside an Arabic line (or
/// the reverse) keeps its own direction and punctuation stays in place.
String isolate(String s) => '\u2068$s\u2069';

/// Arabic-Indic and Persian digits to Western digits, so every number in the
/// app (times, dates, counts) uses one numeral system.
String latinDigits(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(r - 0x0660 + 0x30);
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      b.writeCharCode(r - 0x06F0 + 0x30);
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

/// Surah name in the app language: Arabic name in Arabic, transliteration
/// otherwise.
String surahLabel(BuildContext context, SurahInfo s) =>
    contentIsArabic(context) ? s.arabicName : s.transliteration;

/// "Name 2:255" with the name isolated and the numbers kept left-to-right so
/// the reference reads correctly inside Arabic text.
String verseRef(BuildContext context, SurahInfo s, int ayah) =>
    '${isolate(surahLabel(context, s))} \u2066${s.number}:$ayah\u2069';

/// Reciter name in the app language when the catalogue has an Arabic name.
String reciterLabel(BuildContext context, String english, String? arabic) =>
    contentIsArabic(context) && arabic != null ? arabic : english;

/// Clock time in the phone's own style: 24-hour when the phone is set to it,
/// otherwise 12-hour with AM/PM. Digits are always Western.
String timeLabel(BuildContext context, DateTime t) {
  final locale = Localizations.localeOf(context).toString();
  final h24 = MediaQuery.alwaysUse24HourFormatOf(context);
  return latinDigits(
    (h24 ? DateFormat.Hm(locale) : DateFormat.jm(locale)).format(t),
  );
}

/// The language for the Quran, prayers and names. It follows the menus unless
/// the user chose another one in Settings (for example English menus with
/// Arabic names for surahs and prayers).
class ContentLanguage extends InheritedWidget {
  const ContentLanguage({super.key, required this.code, required super.child});
  final String? code;

  static String of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ContentLanguage>();
    return scope?.code ?? Localizations.localeOf(context).languageCode;
  }

  @override
  bool updateShouldNotify(ContentLanguage old) => old.code != code;
}

bool contentIsArabic(BuildContext context) =>
    ContentLanguage.of(context) == 'ar';

/// Strings in the content language (prayer names and similar).
AppLocalizations contentL(BuildContext context) {
  final code = ContentLanguage.of(context);
  return code == Localizations.localeOf(context).languageCode
      ? AppLocalizations.of(context)
      : lookupAppLocalizations(Locale(code));
}
