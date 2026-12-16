import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/core/time/timezones.dart';
import 'package:muslim/features/location/city_search.dart';

void main() {
  nearestTests();
  late CityIndex index;
  setUpAll(() {
    initTimeZones();
    index = CityIndex.parse(File('assets/data/cities.tsv').readAsStringSync());
  });

  test('index is large', () {
    expect(index.length, greaterThan(20000));
  });

  test('finds Makkah by Arabic and by Latin name', () {
    expect(index.search('مكة').first.place.name, 'Makkah');
    expect(index.search('mecca').first.place.name, 'Makkah');
  });

  test('finds London UK ahead of smaller namesakes', () {
    final r = index.search('london');
    expect(r.first.country, 'United Kingdom');
    expect(r.first.place.timeZone, 'Europe/London');
  });

  test('search ignores case and diacritics in Latin names', () {
    expect(index.search('ISTANBUL').isNotEmpty, isTrue);
    expect(index.search('sao paulo').first.country, 'Brazil');
  });

  test('every city time zone resolves in the IANA data', () {
    final bad = <String>{};
    for (final c in index.all) {
      try {
        locationFor(c.place.timeZone);
      } on UnknownTimeZone {
        bad.add(c.place.timeZone);
      }
    }
    expect(bad, isEmpty);
  });

  test('empty query returns nothing', () {
    expect(index.search('  '), isEmpty);
  });
}

void nearestTests() {
  test('nearest city names a GPS fix', () {
    final index = CityIndex.parse(
      File('assets/data/cities.tsv').readAsStringSync(),
    );
    expect(index.nearest(51.51, -0.13, withinKm: 50)?.place.name, 'London');
    expect(index.nearest(21.43, 39.83, withinKm: 50)?.place.name, 'Makkah');
  });

  test('a fix in the middle of the ocean has no nearby city', () {
    final index = CityIndex.parse(
      File('assets/data/cities.tsv').readAsStringSync(),
    );
    expect(index.nearest(0.0, -30.0, withinKm: 50), isNull);
  });
}
