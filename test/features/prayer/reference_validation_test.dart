import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/prayer/prayer_engine.dart';
import 'package:muslim/core/time/timezones.dart';
import 'package:timezone/timezone.dart' as tz;

/// Reference: registry id `diyanet-timetable-reference` (Ankara, UTC+3).
/// Diyanet uses its own method, so we only demand agreement within 3 minutes
/// under 18/17 angles; any larger gap must be ruled on, not hidden.
const ankaraLat = 39.93, ankaraLon = 32.86;

int _minutes(DateTime utc) {
  final local = utc.add(const Duration(hours: 3));
  return local.hour * 60 + local.minute;
}

int _hm(String s) {
  final p = s.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

void main() {
  final mwl = methods.firstWhere((e) => e.id == 'mwl');

  final cases = <String, List<String>>{
    '2026-12-14': ['06:25', '07:55', '12:48', '15:10', '17:31', '18:56'],
    '2026-12-23': ['06:30', '08:00', '12:52', '15:14', '17:34', '19:00'],
  };
  final names = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

  List<int> diffsFor(String day, List<String> expected) {
    final p = day.split('-').map(int.parse).toList();
    final t = computePrayerTimes(
      date: DateTime.utc(p[0], p[1], p[2]),
      latitude: ankaraLat,
      longitude: ankaraLon,
      method: mwl,
    );
    final got = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
    return [for (var i = 0; i < 6; i++) _minutes(got[i]!) - _hm(expected[i])];
  }

  // Fajr (index 0) and Isha (index 5) are defined by twilight angles, so they
  // test the whole solar calculation. Both must agree with Diyanet within 3 min.
  cases.forEach((day, expected) {
    test('Ankara $day Fajr and Isha match Diyanet within 3 minutes', () {
      final d = diffsFor(day, expected);
      expect(d[0].abs() <= 3, isTrue, reason: 'fajr diff ${d[0]}');
      expect(d[5].abs() <= 3, isTrue, reason: 'isha diff ${d[5]}');
    });
  });

  // Ruling (ledger, 2026-12-14): sunrise, dhuhr, asr and maghrib differ from
  // pure astronomy by steady offsets that look like Diyanet's own margins
  // (about -7, +5, +4, +7 min). They are not a method definition from a
  // source we read; we only assert the offsets are the same on both dates,
  // i.e. the engine tracks the day-to-day movement, and we do not claim a
  // Turkey method.
  test('other Diyanet times differ by consistent offsets on both dates', () {
    final a = diffsFor('2026-12-14', cases['2026-12-14']!);
    final b = diffsFor('2026-12-23', cases['2026-12-23']!);
    for (final i in [1, 2, 3, 4]) {
      expect(
        (a[i] - b[i]).abs() <= 1,
        isTrue,
        reason: '${names[i]}: ${a[i]} vs ${b[i]}',
      );
    }
  });

  // Reference: registry id `london-unified-timetable` (GMT in December).
  // The mosque's method adjusts HMNAO values (sunrise -3, zuhr +5, maghrib +3),
  // so the underlying astronomical values are the published ones with those
  // adjustments removed. Coordinates are our assumption (central London); the
  // timetable states none, hence a 2 minute tolerance. Fajr and Isha are
  // observation-based there and are NOT tested.
  test('London 2026-12-14 sunrise, noon, sunset and both Asr within 2 min', () {
    DateTime h(int hh, int mm) => DateTime.utc(2026, 12, 14, hh, mm);
    final t = computePrayerTimes(
      date: DateTime.utc(2026, 12, 14),
      latitude: 51.5074,
      longitude: -0.1278,
      method: mwl,
    );
    final tHanafi = computePrayerTimes(
      date: DateTime.utc(2026, 12, 14),
      latitude: 51.5074,
      longitude: -0.1278,
      method: mwl,
      asr: AsrMethod.hanafi,
    );
    int d(DateTime? a, DateTime b) => a!.difference(b).inMinutes;
    expect(
      d(t.sunrise, h(7, 59)).abs() <= 2,
      isTrue,
      reason: 'sunrise ${t.sunrise}',
    );
    expect(
      d(t.dhuhr, h(11, 55)).abs() <= 2,
      isTrue,
      reason: 'dhuhr ${t.dhuhr}',
    );
    expect(
      d(t.maghrib, h(15, 52)).abs() <= 2,
      isTrue,
      reason: 'maghrib ${t.maghrib}',
    );
    expect(d(t.asr, h(13, 36)).abs() <= 2, isTrue, reason: 'asr1 ${t.asr}');
    expect(
      d(tHanafi.asr, h(14, 6)).abs() <= 2,
      isTrue,
      reason: 'asr2 ${tHanafi.asr}',
    );
  });

  // Reference: registry id `jakim-solat-sgr01`. The response states no angles,
  // so we only check day-to-day consistency: the gap between engine and JAKIM
  // for each prayer must not move more than 1 minute between 1 and 14 Dec.
  // Coordinates are an assumption (Kuala Lumpur); UTC+8.
  test('Selangor/KL JAKIM offsets are stable between 1 and 14 Dec', () {
    final ref = {
      1: ['05:52', '07:02', '13:05', '16:27', '19:02', '20:16'],
      14: ['05:57', '07:08', '13:11', '16:33', '19:08', '20:22'],
    };
    List<int> diffs(int day) {
      final t = computePrayerTimes(
        date: DateTime.utc(2026, 12, day),
        latitude: 3.139,
        longitude: 101.687,
        method: methods.firstWhere((e) => e.id == 'karachi'),
      );
      final got = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
      return [
        for (var i = 0; i < 6; i++)
          (got[i]!.add(const Duration(hours: 8)).hour * 60 +
                  got[i]!.add(const Duration(hours: 8)).minute) -
              _hm(ref[day]![i]),
      ];
    }

    final a = diffs(1), b = diffs(14);
    for (var i = 0; i < 6; i++) {
      expect((a[i] - b[i]).abs() <= 1, isTrue, reason: '${names[i]}: $a vs $b');
    }
  });

  test('London UTC dhuhr moves less than 3 minutes across DST changes', () {
    initTimeZones();
    final london = tz.getLocation('Europe/London');
    for (final (a, b) in [
      (DateTime.utc(2026, 3, 28), DateTime.utc(2026, 3, 29)),
      (DateTime.utc(2026, 10, 24), DateTime.utc(2026, 10, 25)),
    ]) {
      DateTime dhuhr(DateTime d) => computePrayerTimes(
        date: d,
        latitude: 51.5074,
        longitude: -0.1278,
        method: mwl,
      ).dhuhr!;
      final delta = dhuhr(b).difference(dhuhr(a)).inMinutes.abs() - 1440;
      expect(delta.abs() < 3, isTrue, reason: 'utc shift $delta');
      // Civil clock offset does change by one hour on the transition day.
      final offA = tz.TZDateTime.from(dhuhr(a), london).timeZoneOffset;
      final offB = tz.TZDateTime.from(dhuhr(b), london).timeZoneOffset;
      expect((offA - offB).inMinutes.abs(), 60);
    }
  });
}
