import '../location/place.dart';
import '../prayer/methods.dart';
import '../prayer/schedule_service.dart';

enum AlertStyle { fiveTick, azan, standard, silent }

class AlertSetting {
  const AlertSetting({
    required this.enabled,
    required this.style,
    this.reminderMinutes,
  });
  final bool enabled;
  final AlertStyle style;

  /// Optional extra reminder this many minutes before the prayer.
  final int? reminderMinutes;
}

class PlannedAlert {
  const PlannedAlert({
    required this.id,
    required this.utc,
    required this.prayer,
    required this.style,
    required this.isReminder,
  });
  final int id;
  final DateTime utc;
  final Prayer prayer;
  final AlertStyle style;
  final bool isReminder;
}

/// iOS keeps only the 64 notifications scheduled last (registry
/// `flutter-local-notifications`), so we plan a rolling window below that and
/// replan whenever the app opens, location, method or settings change.
const int maxPlannedAlerts = 60;

/// Stable id: yyyymmdd * 100 + prayerIndex * 10 + (reminder ? 1 : 0).
/// Same prayer and day always map to the same id, so replans overwrite
/// instead of duplicating. Fits in 31 bits until the year 2147.
int alertId(DateTime localDate, Prayer p, bool reminder) =>
    (localDate.year * 10000 + localDate.month * 100 + localDate.day) * 100 +
    p.index * 10 +
    (reminder ? 1 : 0);

List<PlannedAlert> planAlerts({
  required Place place,
  required CalculationMethod method,
  required DateTime nowUtc,
  required Map<Prayer, AlertSetting> settings,
  int days = 14,
  int cap = maxPlannedAlerts,
  AsrMethod asr = AsrMethod.standard,
  bool Function(DateTime localDate)? isRamadan,
}) {
  final out = <PlannedAlert>[];
  // Start one day back so late-evening prayers in far-east zones are not missed.
  final start = nowUtc.subtract(const Duration(days: 1));
  for (var i = 0; i < days + 2; i++) {
    final d = DateTime.utc(start.year, start.month, start.day + i);
    final sched = scheduleFor(
        place: place,
        year: d.year,
        month: d.month,
        day: d.day,
        method: method,
        asr: asr,
        isRamadan: isRamadan?.call(d) ?? false);
    for (final e in sched.entries) {
      final s = settings[e.prayer];
      if (s == null || !s.enabled) continue;
      if (e.utc.isAfter(nowUtc)) {
        out.add(PlannedAlert(
            id: alertId(d, e.prayer, false),
            utc: e.utc,
            prayer: e.prayer,
            style: s.style,
            isReminder: false));
      }
      final lead = s.reminderMinutes;
      if (lead != null) {
        final r = e.utc.subtract(Duration(minutes: lead));
        if (r.isAfter(nowUtc)) {
          out.add(PlannedAlert(
              id: alertId(d, e.prayer, true),
              utc: r,
              prayer: e.prayer,
              style: AlertStyle.standard,
              isReminder: true));
        }
      }
    }
  }
  out.sort((a, b) => a.utc.compareTo(b.utc));
  // Drop duplicates by id (a day can appear twice when the window overlaps).
  final seen = <int>{};
  final unique = [for (final a in out) if (seen.add(a.id)) a];
  final horizon = nowUtc.add(Duration(days: days));
  return unique.where((a) => a.utc.isBefore(horizon)).take(cap).toList();
}
