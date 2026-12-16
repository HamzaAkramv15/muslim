import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/location/city_search.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/prayer/method_recommendation.dart';
import 'package:muslim/features/prayer/methods.dart';

void main() {
  final cities = CityIndex.parse(
    File('assets/data/cities.tsv').readAsStringSync(),
  );

  test('every recommended id is a real method', () {
    final ids = methods.map((m) => m.id).toSet();
    for (final c in [
      'Saudi Arabia',
      'Egypt',
      'Pakistan',
      'United States',
      'Malaysia',
      'Russia',
      'France',
      'Turkey',
      'Narnia',
    ]) {
      expect(ids, contains(recommendedMethodId(c)), reason: c);
    }
  });

  test('regions map to their conventional method', () {
    expect(recommendedMethodId('Saudi Arabia'), 'makkah');
    expect(recommendedMethodId('Egypt'), 'egyptian');
    expect(recommendedMethodId('Pakistan'), 'karachi');
    expect(recommendedMethodId('India'), 'karachi');
    expect(recommendedMethodId('United States'), 'isna');
    expect(recommendedMethodId('Canada'), 'isna');
    expect(recommendedMethodId('Indonesia'), 'singapore');
    expect(recommendedMethodId('Russia'), 'russia');
    expect(recommendedMethodId('Turkey'), 'mwl');
    expect(recommendedMethodId('United Kingdom'), 'mwl');
    expect(recommendedMethodId('Germany'), 'mwl');
  });

  test('country names used in the rules exist in the city data', () {
    final names = {for (final c in cities.all) c.country};
    for (final n in [
      'Saudi Arabia',
      'Egypt',
      'Pakistan',
      'United States',
      'Indonesia',
      'Russia',
      'Turkey',
    ]) {
      expect(names, contains(n));
    }
  });

  test('a GPS place with no name finds its country from the nearest city', () {
    const makkahNearby = Place(
      name: 'GPS',
      latitude: 21.43,
      longitude: 39.83,
      timeZone: 'Asia/Riyadh',
    );
    const londonNearby = Place(
      name: 'GPS',
      latitude: 51.51,
      longitude: -0.12,
      timeZone: 'Europe/London',
    );
    const cairoNearby = Place(
      name: 'GPS',
      latitude: 30.05,
      longitude: 31.24,
      timeZone: 'Africa/Cairo',
    );
    expect(recommendMethodFor(makkahNearby, cities), 'makkah');
    expect(recommendMethodFor(londonNearby, cities), 'mwl');
    expect(recommendMethodFor(cairoNearby, cities), 'egyptian');
  });

  test('far from any city the method is left unchanged (null)', () {
    const mid = Place(
      name: 'GPS',
      latitude: -45,
      longitude: -140,
      timeZone: 'Pacific/Tahiti',
    );
    expect(recommendMethodFor(mid, cities), isNull);
  });

  test('the new methods carry the angles published by praytimes.org', () {
    final s = methods.firstWhere((m) => m.id == 'singapore');
    final r = methods.firstWhere((m) => m.id == 'russia');
    expect((s.fajrAngle, s.ishaAngle), (20.0, 18.0));
    expect((r.fajrAngle, r.ishaAngle), (16.0, 15.0));
  });
}
