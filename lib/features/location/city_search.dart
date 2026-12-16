import 'dart:math' as math;

import 'place.dart';

class City {
  City(
    this.place,
    this.country,
    this.arabic,
    this.population,
    this.ascii,
    this.alternates,
  ) : folded = [
        place.name,
        ascii,
        arabic,
        ...alternates,
      ].map(_fold).where((n) => n.isNotEmpty).toList();
  final Place place;
  final String country;
  final String arabic;
  final int population;
  final String ascii;
  final List<String> alternates;

  /// Lower-cased names, computed once so searching is cheap per keystroke.
  final List<String> folded;
}

String _fold(String s) => s.toLowerCase().trim();

/// Offline city list from GeoNames cities15000 (CC BY 4.0, registry id
/// `geonames-cities`). Attribution is shown on the licences page.
class CityIndex {
  CityIndex._(this.all);
  final List<City> all;
  int get length => all.length;

  static CityIndex parse(String tsv) {
    final out = <City>[];
    for (final line in tsv.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final f = line.split('\t');
      if (f.length < 8) continue;
      final lat = double.tryParse(f[4]);
      final lon = double.tryParse(f[5]);
      if (lat == null || lon == null || f[6].isEmpty) continue;
      out.add(
        City(
          Place(name: f[0], latitude: lat, longitude: lon, timeZone: f[6]),
          f[3],
          f[2],
          int.tryParse(f[7]) ?? 0,
          f[1],
          f.length > 8 && f[8].isNotEmpty ? f[8].split(';') : const [],
        ),
      );
    }
    return CityIndex._(out);
  }

  /// Prefix matches first, then substring matches; larger cities first.
  List<City> search(String query, {int limit = 20}) {
    final q = _fold(query);
    if (q.isEmpty) return const [];
    final starts = <City>[];
    final contains = <City>[];
    for (final c in all) {
      if (c.folded.any((n) => n.startsWith(q))) {
        starts.add(c);
      } else if (c.folded.any((n) => n.contains(q))) {
        contains.add(c);
      }
      // `all` is sorted by population, so lists stay ordered.
    }
    return [...starts, ...contains].take(limit).toList();
  }

  /// Closest listed city within [withinKm] (haversine), or null.
  City? nearest(double latitude, double longitude, {double withinKm = 50}) {
    City? best;
    var bestKm = withinKm;
    for (final c in all) {
      final km = _haversineKm(
        latitude,
        longitude,
        c.place.latitude,
        c.place.longitude,
      );
      if (km < bestKm) {
        bestKm = km;
        best = c;
      }
    }
    return best;
  }
}

double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 6371.0088 * 2 * math.asin(math.sqrt(a.toDouble()));
}
