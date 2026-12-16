import 'dart:convert';

import '../prayer/methods.dart';
import '../prayer/schedule_service.dart';
import '../location/place.dart';

/// Key under which the Android home-screen widget reads its data. The
/// shared_preferences plugin stores it as `flutter.widget.v1` in
/// `FlutterSharedPreferences`, which the native widget opens directly.
const widgetPrefsKey = 'widget.v1';

/// JSON for the next-prayer and timetable widget: five prayer times for three
/// days as [utcMillis, offsetMillis] pairs (the offset is the place's clock
/// offset at that moment, so the widget shows the place's time, DST included),
/// plus the localized prayer names. Nothing here is a religious statement.
String buildWidgetJson({
  required Place place,
  required CalculationMethod method,
  required AsrMethod asr,
  required DateTime localToday,
  required Map<String, String> names,
  required String nextLabel,
  required bool Function(DateTime) isRamadan,
  int days = 3,
}) {
  const five = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  final out = <Map<String, List<int>>>[];
  for (var i = 0; i < days; i++) {
    final d = DateTime(localToday.year, localToday.month, localToday.day + i);
    final sched = scheduleFor(
      place: place,
      year: d.year,
      month: d.month,
      day: d.day,
      method: method,
      asr: asr,
      isRamadan: isRamadan(d),
    );
    final day = <String, List<int>>{};
    for (final e in sched.entries) {
      if (five.contains(e.prayer.name)) {
        day[e.prayer.name] = [
          e.utc.millisecondsSinceEpoch,
          e.local.timeZoneOffset.inMilliseconds,
        ];
      }
    }
    out.add(day);
  }
  return jsonEncode({
    'place': place.name,
    'nextLabel': nextLabel,
    'names': names,
    'days': out,
  });
}
