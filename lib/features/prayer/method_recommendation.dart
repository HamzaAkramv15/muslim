import 'dart:math' as math;

import '../location/city_search.dart';
import '../location/place.dart';

/// Which calculation method to use where. The app picks it for the user when
/// a place is chosen and always shows which one it used; it can be changed in
/// Settings. Region choices follow the conventions listed by praytimes.org
/// (registry `prayer-method-definitions`): Umm al-Qura for the Arabian
/// Peninsula, Egyptian Authority for Egypt and nearby Arab countries,
/// University of Islamic Sciences Karachi for South Asia, ISNA for North
/// America, the Singapore method (20/18) for Southeast Asia, the Russian
/// Muslims' Spiritual Administration (16/15) for Russia, and the Muslim World
/// League everywhere else (Europe, Turkey, the rest of Asia and Africa).
/// This is a convention, not a ruling, and has not been reviewed.
const _makkah = {'Saudi Arabia', 'Yemen', 'Oman', 'Bahrain', 'Qatar'};
const _egyptian = {
  'Egypt',
  'Sudan',
  'South Sudan',
  'Libya',
  'Syria',
  'Lebanon',
  'Palestinian Territory',
  'Iraq',
};
const _karachi = {
  'Pakistan',
  'India',
  'Bangladesh',
  'Afghanistan',
  'Nepal',
  'Sri Lanka',
  'Bhutan',
  'Maldives',
  'United Arab Emirates',
  'Jordan',
};
const _isna = {
  'United States',
  'Canada',
  'Mexico',
  'Puerto Rico',
  'U.S. Virgin Islands',
  'Bermuda',
};
const _singapore = {'Singapore', 'Malaysia', 'Indonesia', 'Brunei'};
const _russia = {'Russia'};

String recommendedMethodId(String country) {
  if (_makkah.contains(country)) return 'makkah';
  if (_egyptian.contains(country)) return 'egyptian';
  if (_karachi.contains(country)) return 'karachi';
  if (_isna.contains(country)) return 'isna';
  if (_singapore.contains(country)) return 'singapore';
  if (_russia.contains(country)) return 'russia';
  return 'mwl';
}

double _km(double la1, double lo1, double la2, double lo2) {
  double r(double d) => d * math.pi / 180;
  final a =
      math.pow(math.sin(r(la2 - la1) / 2), 2) +
      math.cos(r(la1)) *
          math.cos(r(la2)) *
          math.pow(math.sin(r(lo2 - lo1) / 2), 2);
  return 6371 * 2 * math.asin(math.sqrt(a.toDouble()));
}

/// The country of the city closest to [p] (within 400 km), for places that
/// came from GPS and so carry no country name. Null when nothing is near.
String? countryNear(Place p, CityIndex cities) {
  City? best;
  var bestKm = 400.0;
  for (final c in cities.all) {
    final d = _km(p.latitude, p.longitude, c.place.latitude, c.place.longitude);
    if (d < bestKm) {
      bestKm = d;
      best = c;
    }
  }
  return best?.country;
}

/// The method id to use for [p], or null if the country cannot be found (then
/// the existing choice is kept).
String? recommendMethodFor(Place p, CityIndex cities) {
  final country = countryNear(p, cities);
  return country == null ? null : recommendedMethodId(country);
}
