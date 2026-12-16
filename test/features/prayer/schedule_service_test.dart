import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/prayer/schedule_service.dart';
import 'package:muslim/core/time/timezones.dart';

void main() {
  setUpAll(initTimeZones);
  roundingTests();
  ramadanTests();
  final mwl = methods.firstWhere((e) => e.id == 'mwl');
  const london = Place(
    name: 'London',
    latitude: 51.5074,
    longitude: -0.1278,
    timeZone: 'Europe/London',
  );
  const ankara = Place(
    name: 'Ankara',
    latitude: 39.93,
    longitude: 32.86,
    timeZone: 'Europe/Istanbul',
  );

  test('Ankara local fajr on 2026-12-14 is about 06:25 local', () {
    final day = scheduleFor(
      place: ankara,
      year: 2026,
      month: 12,
      day: 14,
      method: mwl,
    );
    final f = day.entries.firstWhere((e) => e.prayer == Prayer.fajr).local;
    expect(f.hour, 6);
    expect((f.minute - 25).abs() <= 2, isTrue);
    expect(f.timeZoneOffset.inHours, 3);
  });

  test(
    'London dhuhr local clock jumps one hour at the 2026-03-29 DST change',
    () {
      int clock(int day) {
        final d = scheduleFor(
          place: london,
          year: 2026,
          month: 3,
          day: day,
          method: mwl,
        );
        final z = d.entries.firstWhere((e) => e.prayer == Prayer.dhuhr).local;
        return z.hour * 60 + z.minute;
      }

      final jump = clock(29) - clock(28);
      expect(jump, closeTo(60, 3));
    },
  );

  test('next prayer after isha is tomorrow fajr', () {
    final p = nextPrayer(
      place: ankara,
      method: mwl,
      nowUtc: DateTime.utc(2026, 12, 14, 19, 0),
    ); // 22:00 local
    expect(p.prayer, Prayer.fajr);
    expect(p.local.day, 15);
  });

  test('missing time is reported as unavailable, not invented', () {
    const tromso = Place(
      name: 'Tromso',
      latitude: 69.65,
      longitude: 18.96,
      timeZone: 'Europe/Oslo',
    );
    final d = scheduleFor(
      place: tromso,
      year: 2026,
      month: 6,
      day: 21,
      method: mwl,
    );
    expect(d.unavailable, isNotEmpty);
  });
}

void roundingTests() {
  final mwl = methods.firstWhere((e) => e.id == 'mwl');
  const ankara = Place(
    name: 'Ankara',
    latitude: 39.93,
    longitude: 32.86,
    timeZone: 'Europe/Istanbul',
  );

  test('start times are rounded up to the minute, never shown early', () {
    final d = scheduleFor(
      place: ankara,
      year: 2026,
      month: 12,
      day: 14,
      method: mwl,
    );
    final maghrib = d.entries.firstWhere((e) => e.prayer == Prayer.maghrib);
    // exact value is 17:23:58 local; shown and alerted at 17:24.
    expect(maghrib.local.minute, 24);
    expect(maghrib.local.second, 0);
    expect(maghrib.utc.isBefore(maghrib.exactUtc), isFalse);
    expect(maghrib.utc.difference(maghrib.exactUtc).inSeconds, lessThan(60));
  });

  test('sunrise is rounded down so the end of Fajr is never late', () {
    final d = scheduleFor(
      place: ankara,
      year: 2026,
      month: 12,
      day: 14,
      method: mwl,
    );
    final sr = d.entries.firstWhere((e) => e.prayer == Prayer.sunrise);
    expect(sr.local.minute, 2); // exact 08:02:12
    expect(sr.utc.isAfter(sr.exactUtc), isFalse);
    expect(sr.exactUtc.difference(sr.utc).inSeconds, lessThan(60));
  });

  test('every displayed time has zero seconds', () {
    final d = scheduleFor(
      place: ankara,
      year: 2026,
      month: 6,
      day: 21,
      method: mwl,
    );
    expect(d.entries.every((e) => e.local.second == 0), isTrue);
  });
}

void ramadanTests() {
  final makkah = methods.firstWhere((e) => e.id == 'makkah');
  const place = Place(
    name: 'Makkah',
    latitude: 21.42664,
    longitude: 39.82563,
    timeZone: 'Asia/Riyadh',
  );

  test(
    'Ramadan flag moves Makkah-method Isha by 30 minutes in the schedule',
    () {
      DateTime isha(bool r) => scheduleFor(
        place: place,
        year: 2026,
        month: 12,
        day: 14,
        method: makkah,
        isRamadan: r,
      ).entries.firstWhere((e) => e.prayer == Prayer.isha).utc;
      expect(isha(true).difference(isha(false)).inMinutes, 30);
    },
  );

  test('nextPrayer honours the Ramadan flag', () {
    final off = nextPrayer(
      place: place,
      method: makkah,
      nowUtc: DateTime.utc(2026, 12, 14, 15, 30),
    );
    final on = nextPrayer(
      place: place,
      method: makkah,
      nowUtc: DateTime.utc(2026, 12, 14, 15, 30),
      isRamadan: true,
    );
    expect(off.prayer, Prayer.isha);
    expect(on.utc.difference(off.utc).inMinutes, 30);
  });
}
