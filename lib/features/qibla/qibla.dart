import 'dart:math' as math;

/// Kaaba coordinates, registry id `kaaba-coordinates` (secondary source;
/// reviewers should confirm against an official one).
const double kaabaLatitude = 21.4225;
const double kaabaLongitude = 39.82617;
const double _earthRadiusKm = 6371.0088;

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;

/// Initial great-circle bearing from the given place to the Kaaba, in degrees
/// clockwise from TRUE north (0..360). Null at the Kaaba itself.
double? qiblaBearing(double latitude, double longitude) {
  final p1 = _rad(latitude), p2 = _rad(kaabaLatitude);
  final dl = _rad(kaabaLongitude - longitude);
  final y = math.sin(dl) * math.cos(p2);
  final x =
      math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
  if (x.abs() < 1e-12 && y.abs() < 1e-12) return null;
  return (_deg(math.atan2(y, x)) + 360) % 360;
}

double distanceToKaabaKm(double latitude, double longitude) {
  final p1 = _rad(latitude), p2 = _rad(kaabaLatitude);
  final dp = p2 - p1;
  final dl = _rad(kaabaLongitude - longitude);
  final a =
      math.pow(math.sin(dp / 2), 2) +
      math.cos(p1) * math.cos(p2) * math.pow(math.sin(dl / 2), 2);
  return _earthRadiusKm * 2 * math.asin(math.sqrt(a.toDouble()));
}

/// Signed degrees to turn: positive = turn right (clockwise), range -180..180.
double turnToQibla({required double heading, required double bearing}) {
  var d = (bearing - heading) % 360;
  if (d > 180) d -= 360;
  if (d <= -180) d += 360;
  return d;
}

/// Magnetic heading plus declination gives true heading. With no declination
/// available the result is null: callers must then say the heading is
/// magnetic and the Qibla needle may be off by the local declination.
double? trueHeading({required double magnetic, required double? declination}) {
  if (declination == null) return null;
  return (magnetic + declination) % 360;
}
