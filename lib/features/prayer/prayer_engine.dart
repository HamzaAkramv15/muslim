import 'dart:math' as math;

import 'methods.dart';

/// Prayer instants in UTC. A null value means the time does not exist at this
/// place and date under the chosen rules; callers must say so, never guess.
class PrayerTimes {
  const PrayerTimes({
    this.fajr,
    this.sunrise,
    this.dhuhr,
    this.asr,
    this.maghrib,
    this.isha,
    this.estimated = const {},
  });
  final DateTime? fajr, sunrise, dhuhr, asr, maghrib, isha;

  /// Prayers ('fajr' or 'isha') whose time was replaced by a high-latitude
  /// rule because the twilight angle is not reached or exceeds the night
  /// portion. The UI must show these as estimates, never as plain times.
  final Map<String, HighLatitudeRule> estimated;
}

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;
double _fixAngle(double a) => a - 360 * (a / 360).floor();
double _fixHour(double h) => h - 24 * (h / 24).floor();

double _julian(int y, int m, int d) {
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  return (365.25 * (y + 4716)).floor() +
      (30.6001 * (m + 1)).floor() +
      d +
      b -
      1524.5;
}

/// Standard low-precision solar position (declination degrees, equation of
/// time hours), as used by the public praytimes.org algorithm.
(double decl, double eqt) _sun(double jd) {
  final d = jd - 2451545.0;
  final g = _fixAngle(357.529 + 0.98560028 * d);
  final q = _fixAngle(280.459 + 0.98564736 * d);
  final l = _fixAngle(
    q + 1.915 * math.sin(_rad(g)) + 0.020 * math.sin(_rad(2 * g)),
  );
  final e = 23.439 - 0.00000036 * d;
  final ra = _fixHour(
    _deg(math.atan2(math.cos(_rad(e)) * math.sin(_rad(l)), math.cos(_rad(l)))) /
        15,
  );
  final eqt = q / 15 - ra;
  final decl = _deg(math.asin(math.sin(_rad(e)) * math.sin(_rad(l))));
  return (decl, eqt);
}

double? _acosDeg(double x) =>
    (x < -1 || x > 1 || x.isNaN) ? null : _deg(math.acos(x));

/// [date] is the local calendar date (only y/m/d are used). Results are UTC.
PrayerTimes computePrayerTimes({
  required DateTime date,
  required double latitude,
  required double longitude,
  required CalculationMethod method,
  AsrMethod asr = AsrMethod.standard,
  HighLatitudeRule highLatitude = HighLatitudeRule.angleBased,
  bool isRamadan = false,
}) {
  final jd0 = _julian(date.year, date.month, date.day) - longitude / (15 * 24);
  (double, double) sunAt(double hours) => _sun(jd0 + hours / 24);

  final dhuhrSolar = _fixHour(12 - sunAt(12).$2);

  double? hourAngleTime(double angle, double approx, {bool ccw = false}) {
    final decl = sunAt(approx).$1;
    final v =
        (-math.sin(_rad(angle)) -
            math.sin(_rad(decl)) * math.sin(_rad(latitude))) /
        (math.cos(_rad(decl)) * math.cos(_rad(latitude)));
    final h = _acosDeg(v);
    if (h == null) return null;
    return dhuhrSolar + (ccw ? -h : h) / 15;
  }

  double? asrTime(double factor, double approx) {
    final decl = sunAt(approx).$1;
    final x = factor + math.tan(_rad((latitude - decl).abs()));
    final a = _deg(math.atan(1 / x)); // arccot
    final v =
        (math.sin(_rad(a)) - math.sin(_rad(decl)) * math.sin(_rad(latitude))) /
        (math.cos(_rad(decl)) * math.cos(_rad(latitude)));
    final h = _acosDeg(v);
    return h == null ? null : dhuhrSolar + h / 15;
  }

  const horizon = 0.833;
  var sunrise = hourAngleTime(horizon, 6, ccw: true);
  var sunset = hourAngleTime(horizon, 18);
  var fajr = hourAngleTime(method.fajrAngle, 5, ccw: true);
  var isha = method.ishaAngle != null
      ? hourAngleTime(method.ishaAngle!, 18)
      : null;
  final asrT = asrTime(asr == AsrMethod.hanafi ? 2 : 1, 13);

  if (method.ishaMinutesAfterMaghrib != null && sunset != null) {
    isha =
        sunset +
        (method.ishaMinutesAfterMaghrib! +
                (isRamadan ? method.ramadanIshaExtraMinutes : 0)) /
            60;
  }
  final estimated = <String, HighLatitudeRule>{};

  // High-latitude fallback only when sunrise and sunset exist but a twilight
  // time does not (or exceeds the night portion).
  if (sunrise != null && sunset != null) {
    final night = _fixHour(sunrise - sunset);
    double portion(double angle) => switch (highLatitude) {
      HighLatitudeRule.middleOfNight => 0.5,
      HighLatitudeRule.oneSeventh => 1 / 7,
      HighLatitudeRule.angleBased => angle / 60,
    };
    if (fajr == null || (sunrise - fajr) > portion(method.fajrAngle) * night) {
      fajr = sunrise - portion(method.fajrAngle) * night;
      estimated['fajr'] = highLatitude;
    }
    if (method.ishaAngle != null &&
        (isha == null ||
            (isha - sunset) > portion(method.ishaAngle!) * night)) {
      isha = sunset + portion(method.ishaAngle!) * night;
      estimated['isha'] = highLatitude;
    }
  }

  final base = DateTime.utc(date.year, date.month, date.day);
  DateTime? toUtc(double? solarHours) => solarHours == null
      ? null
      : base.add(
          Duration(
            microseconds: ((solarHours - longitude / 15) * 3600 * 1e6).round(),
          ),
        );

  return PrayerTimes(
    fajr: toUtc(fajr),
    sunrise: toUtc(sunrise),
    dhuhr: toUtc(dhuhrSolar),
    asr: toUtc(asrT),
    maghrib: toUtc(sunset),
    isha: toUtc(isha),
    estimated: estimated,
  );
}
