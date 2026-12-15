import 'package:geomag/geomag.dart';

/// Magnetic declination in degrees east of true north at a place and date,
/// from the bundled WMM-2015v2 coefficients (registry id `geomag-package`).
/// That model is older than the date it is asked about, so the value is an
/// approximation and the UI must say so. Null if the model cannot answer.
double? magneticDeclination(double latitude, double longitude, DateTime date) {
  try {
    return GeoMag().calculate(latitude, longitude, 0, date).dec;
  } catch (_) {
    return null;
  }
}
