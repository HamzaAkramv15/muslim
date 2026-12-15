import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/prayer/prayer_engine.dart';

CalculationMethod mwl() => methods.firstWhere((e) => e.id == 'mwl');

void main() {
  extraTests();
  test('times are ordered for London 2026-06-21 under MWL', () {
    final t = computePrayerTimes(
        date: DateTime.utc(2026, 6, 21),
        latitude: 51.5074,
        longitude: -0.1278,
        method: mwl());
    final list = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
    expect(list.every((e) => e != null), isTrue);
    for (var i = 1; i < list.length; i++) {
      expect(list[i]!.isAfter(list[i - 1]!), isTrue, reason: 'index $i');
    }
  });

  test('hanafi asr is later than standard asr', () {
    DateTime asr(AsrMethod a) => computePrayerTimes(
            date: DateTime.utc(2026, 12, 14),
            latitude: 39.93,
            longitude: 32.86,
            method: mwl(),
            asr: a)
        .asr!;
    expect(asr(AsrMethod.hanafi).isAfter(asr(AsrMethod.standard)), isTrue);
  });

  test('equator and southern hemisphere are ordered', () {
    for (final (lat, lon) in [(-33.8688, 151.2093), (0.0, 36.8)]) {
      final t = computePrayerTimes(
          date: DateTime.utc(2026, 12, 14),
          latitude: lat,
          longitude: lon,
          method: mwl());
      final list = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
      expect(list.every((e) => e != null), isTrue, reason: '$lat');
      for (var i = 1; i < list.length; i++) {
        expect(list[i]!.isAfter(list[i - 1]!), isTrue, reason: '$lat $i');
      }
    }
  });

  test('polar summer (Tromso) never throws and reports unavailable times', () {
    final t = computePrayerTimes(
        date: DateTime.utc(2026, 6, 21),
        latitude: 69.65,
        longitude: 18.96,
        method: mwl());
    expect(t.fajr == null || t.isha == null || t.sunrise == null, isTrue);
  });
}

void extraTests() {
  test('high-latitude estimates are flagged, normal times are not', () {
    final summer = computePrayerTimes(
        date: DateTime.utc(2026, 6, 21),
        latitude: 51.5074,
        longitude: -0.1278,
        method: mwl());
    expect(summer.estimated.keys, contains('fajr'));
    final winter = computePrayerTimes(
        date: DateTime.utc(2026, 12, 14),
        latitude: 51.5074,
        longitude: -0.1278,
        method: mwl());
    expect(winter.estimated, isEmpty);
  });

  test('makkah isha is 30 minutes later in Ramadan only when asked', () {
    final makkah = methods.firstWhere((e) => e.id == 'makkah');
    DateTime isha(bool r) => computePrayerTimes(
            date: DateTime.utc(2026, 12, 14),
            latitude: 21.4225,
            longitude: 39.82617,
            method: makkah,
            isRamadan: r)
        .isha!;
    expect(isha(true).difference(isha(false)).inMinutes, 30);
    final base = computePrayerTimes(
        date: DateTime.utc(2026, 12, 14),
        latitude: 21.4225,
        longitude: 39.82617,
        method: makkah);
    expect(isha(false).difference(base.maghrib!).inMinutes, 90);
  });

  test('date line: Auckland and Honolulu land on the requested local day', () {
    for (final (lat, lon, offsetH) in [
      (-36.8485, 174.7633, 13), // Auckland, NZDT in December
      (21.3069, -157.8583, -10), // Honolulu, HST
    ]) {
      final t = computePrayerTimes(
          date: DateTime.utc(2026, 12, 14),
          latitude: lat,
          longitude: lon,
          method: mwl());
      for (final e in [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha]) {
        final local = e!.add(Duration(hours: offsetH));
        expect(local.day, 14, reason: 'lat $lat $e -> $local');
      }
    }
  });
}
