import 'package:timezone/timezone.dart' as tz;

import '../../core/time/timezones.dart';
import '../location/place.dart';
import 'methods.dart';
import 'prayer_engine.dart';

enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

class ScheduleEntry {
  const ScheduleEntry(
    this.prayer,
    this.utc,
    this.local, {
    required this.exactUtc,
    this.estimatedBy,
  });
  final Prayer prayer;

  /// The time shown and used for alerts: whole minutes, rounded so a start
  /// time is never shown before it happens (up) and sunrise, the end of
  /// Fajr, never after it (down).
  final DateTime utc;

  /// The calculated instant before rounding (kept for diagnostics).
  final DateTime exactUtc;
  final tz.TZDateTime local;

  /// Non-null when a high-latitude rule produced this time (show as estimate).
  final HighLatitudeRule? estimatedBy;
}

class DaySchedule {
  const DaySchedule(this.entries, this.unavailable);
  final List<ScheduleEntry> entries;

  /// Prayers with no valid time for this place and day. Show the limitation.
  final List<Prayer> unavailable;
}

DateTime _roundedForDisplay(DateTime exact, Prayer p) {
  const minute = 60 * 1000;
  final ms = exact.millisecondsSinceEpoch;
  final floor = ms - (ms % minute);
  final out = p == Prayer.sunrise || ms % minute == 0 ? floor : floor + minute;
  return DateTime.fromMillisecondsSinceEpoch(out, isUtc: true);
}

/// Local-clock schedule for one civil date at [place]. Times come from
/// [computePrayerTimes] and are converted with IANA rules, so DST is handled
/// by data, not by adding an hour. Requires tz data to be initialised.
DaySchedule scheduleFor({
  required Place place,
  required int year,
  required int month,
  required int day,
  required CalculationMethod method,
  AsrMethod asr = AsrMethod.standard,
  HighLatitudeRule highLatitude = HighLatitudeRule.angleBased,
  bool isRamadan = false,
}) {
  final loc = locationFor(place.timeZone);
  final t = computePrayerTimes(
    date: DateTime.utc(year, month, day),
    latitude: place.latitude,
    longitude: place.longitude,
    method: method,
    asr: asr,
    highLatitude: highLatitude,
    isRamadan: isRamadan,
  );
  final raw = <Prayer, DateTime?>{
    Prayer.fajr: t.fajr,
    Prayer.sunrise: t.sunrise,
    Prayer.dhuhr: t.dhuhr,
    Prayer.asr: t.asr,
    Prayer.maghrib: t.maghrib,
    Prayer.isha: t.isha,
  };
  final entries = <ScheduleEntry>[];
  final missing = <Prayer>[];
  raw.forEach((p, utc) {
    if (utc == null) {
      missing.add(p);
    } else {
      final shown = _roundedForDisplay(utc, p);
      entries.add(
        ScheduleEntry(
          p,
          shown,
          tz.TZDateTime.from(shown, loc),
          exactUtc: utc,
          estimatedBy: t.estimated[p.name],
        ),
      );
    }
  });
  return DaySchedule(entries, missing);
}

/// First prayer (not sunrise) after [nowUtc], looking at yesterday, today and
/// tomorrow in the place's local calendar so edge cases around midnight work.
ScheduleEntry nextPrayer({
  required Place place,
  required CalculationMethod method,
  required DateTime nowUtc,
  AsrMethod asr = AsrMethod.standard,
  bool isRamadan = false,
}) {
  final loc = locationFor(place.timeZone);
  final localNow = tz.TZDateTime.from(nowUtc, loc);
  for (var offset = 0; offset <= 2; offset++) {
    final d = DateTime(localNow.year, localNow.month, localNow.day + offset);
    final sched = scheduleFor(
      place: place,
      year: d.year,
      month: d.month,
      day: d.day,
      method: method,
      asr: asr,
      isRamadan: isRamadan,
    );
    final upcoming =
        sched.entries
            .where((e) => e.prayer != Prayer.sunrise && e.utc.isAfter(nowUtc))
            .toList()
          ..sort((a, b) => a.utc.compareTo(b.utc));
    if (upcoming.isNotEmpty) return upcoming.first;
  }
  throw StateError('no prayer time found in the next two days');
}
