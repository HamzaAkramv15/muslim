import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/qibla/qibla.dart';

void main() {
  // Reference bearings are standard great-circle results computed from the
  // Kaaba coordinates in registry `kaaba-coordinates` (21.4225, 39.82617).
  test('London bearing to the Kaaba is about 119 degrees', () {
    expect(qiblaBearing(51.5074, -0.1278), closeTo(119.0, 1.0));
  });

  test('New York bearing is about 58 degrees', () {
    expect(qiblaBearing(40.7128, -74.0060), closeTo(58.5, 1.0));
  });

  test('Jakarta bearing is about 295 degrees', () {
    expect(qiblaBearing(-6.2088, 106.8456), closeTo(295.0, 1.0));
  });

  test('distance London to Kaaba is about 4,800 km', () {
    expect(distanceToKaabaKm(51.5074, -0.1278), closeTo(4800, 150));
  });

  test('at the Kaaba itself the bearing is undefined (null)', () {
    expect(qiblaBearing(21.4225, 39.82617), isNull);
  });

  test('heading advice rotates the right way and normalises', () {
    expect(turnToQibla(heading: 350, bearing: 10), closeTo(20, 1e-9));
    expect(turnToQibla(heading: 10, bearing: 350), closeTo(-20, 1e-9));
  });

  test('true heading applies declination; null declination stays magnetic', () {
    expect(trueHeading(magnetic: 100, declination: 5), 105);
    expect(trueHeading(magnetic: 358, declination: 5), 3);
    expect(trueHeading(magnetic: 100, declination: null), isNull);
  });
}
