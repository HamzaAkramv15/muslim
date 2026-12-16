import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/core/time/timezones.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/prayer/methods.dart';

import 'package:muslim/features/widget/widget_data.dart';

void main() {
  setUpAll(initTimeZones);
  const ankara = Place(
    name: 'Ankara',
    latitude: 39.93,
    longitude: 32.86,
    timeZone: 'Europe/Istanbul',
  );

  test('three days of five prayers with the place offset and names', () {
    final j = jsonDecode(
      buildWidgetJson(
        place: ankara,
        method: methods.first,
        asr: AsrMethod.standard,
        localToday: DateTime(2026, 12, 14),
        names: {'fajr': 'Fajr'},
        nextLabel: 'Next prayer',
        isRamadan: (_) => false,
      ),
    ) as Map<String, dynamic>;
    expect(j['place'], 'Ankara');
    expect(j['nextLabel'], 'Next prayer');
    final days = (j['days'] as List).cast<Map<String, dynamic>>();
    expect(days, hasLength(3));
    for (final d in days) {
      expect(d.keys.toSet(), {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'});
      for (final v in d.values) {
        // Istanbul is UTC+3 all year.
        expect((v as List)[1], 3 * 3600 * 1000);
      }
    }
    final a = days[0]['fajr'][0] as int;
    final b = days[1]['fajr'][0] as int;
    expect(b - a, closeTo(24 * 3600 * 1000, 5 * 60 * 1000));
  });
}
