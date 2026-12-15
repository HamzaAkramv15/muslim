import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/qibla/declination.dart';
import 'package:muslim/features/qibla/qibla.dart';

// These are coarse sanity bands for places whose declination is large and
// well known (strongly east in Seattle, strongly west in eastern Canada, small
// in London). They are NOT reference values: the registry still needs an
// independent source (NOAA calculator) before the number is quoted.
void main() {
  final d = DateTime.utc(2026, 12, 15);
  test('declination has the right sign and size in known regions', () {
    expect(magneticDeclination(47.6, -122.3, d)!, inInclusiveRange(12, 18));
    expect(magneticDeclination(47.56, -52.7, d)!, inInclusiveRange(-24, -16));
    expect(magneticDeclination(51.5, -0.13, d)!.abs(), lessThan(4));
  });

  test('true heading adds declination to the magnetic heading', () {
    expect(trueHeading(magnetic: 350, declination: 15), closeTo(5, 1e-9));
    expect(trueHeading(magnetic: 10, declination: -15), closeTo(355, 1e-9));
    expect(trueHeading(magnetic: 10, declination: null), isNull);
  });
}
