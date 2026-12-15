import '../features/notifications/alert_planner.dart';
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

String methodName(AppLocalizations l, String id) => switch (id) {
      'mwl' => l.methodMwl,
      'isna' => l.methodIsna,
      'egyptian' => l.methodEgyptian,
      'karachi' => l.methodKarachi,
      'makkah' => l.methodMakkah,
      _ => id,
    };

String alertStyleLabel(AppLocalizations l, AlertStyle s) => switch (s) {
      AlertStyle.fiveTick => l.alertStyleFiveTick,
      AlertStyle.azan => l.alertStyleAzan,
      AlertStyle.standard => l.alertStyleStandard,
      AlertStyle.silent => l.alertStyleSilent,
    };

/// Right-to-left scripts among the bundled translations.
bool isRtlLanguage(String code) => const {'ar', 'ur', 'fa', 'he'}.contains(code);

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
