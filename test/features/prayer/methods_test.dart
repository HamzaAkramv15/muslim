import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/prayer/methods.dart';

void main() {
  CalculationMethod m(String id) => methods.firstWhere((e) => e.id == id);

  test('method angles match the registry entry', () {
    expect((m('mwl').fajrAngle, m('mwl').ishaAngle), (18.0, 17.0));
    expect((m('egyptian').fajrAngle, m('egyptian').ishaAngle), (19.5, 17.5));
    expect((m('karachi').fajrAngle, m('karachi').ishaAngle), (18.0, 18.0));
    expect((m('isna').fajrAngle, m('isna').ishaAngle), (15.0, 15.0));
    expect(m('makkah').fajrAngle, 18.5);
    expect(m('makkah').ishaMinutesAfterMaghrib, 90);
    expect(m('makkah').ishaAngle, isNull);
  });

  test('every method cites prayer-method-definitions', () {
    for (final e in methods) {
      expect(e.sourceId, 'prayer-method-definitions');
    }
  });
}
