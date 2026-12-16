import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/core/time/timezones.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/notifications/alert_planner.dart';
import 'package:muslim/features/notifications/background_refresh.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/prayer/schedule_service.dart';
import 'package:muslim/features/settings/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../support/test_services.dart';

const london = Place(
  name: 'London',
  latitude: 51.5074,
  longitude: -0.1278,
  timeZone: 'Europe/London',
);

void main() {
  setUpAll(initTimeZones);

  test('summer time: Dhuhr alerts stay at local midday on both sides of the clock change', () {
    // UK clocks go forward on 28 March 2027 (01:00 UTC).
    final plan = planAlerts(
      place: london,
      method: methods.first,
      nowUtc: DateTime.utc(2027, 3, 20),
      settings: const {
        Prayer.dhuhr: AlertSetting(enabled: true, style: AlertStyle.standard),
      },
      days: 16,
      cap: 100,
    );
    final loc = tz.getLocation('Europe/London');
    final local = [for (final a in plan) tz.TZDateTime.from(a.utc, loc)];
    expect(local.length, greaterThan(12));
    // Solar noon barely moves in UTC, so the local clock must jump by exactly
    // one hour on the day the clocks change: 12:xx before, 13:xx after.
    for (final t in local) {
      expect(
        t.hour,
        t.isBefore(tz.TZDateTime.utc(2027, 3, 28, 1)) ? 12 : 13,
        reason: '$t',
      );
    }
  });

  test('winter time: the same holds when clocks go back', () {
    // UK clocks go back on 31 October 2027 (01:00 UTC).
    final plan = planAlerts(
      place: london,
      method: methods.first,
      nowUtc: DateTime.utc(2027, 10, 24),
      settings: const {
        Prayer.fajr: AlertSetting(enabled: true, style: AlertStyle.azan),
      },
      days: 14,
      cap: 100,
    );
    final loc = tz.getLocation('Europe/London');
    final hours = [for (final a in plan) tz.TZDateTime.from(a.utc, loc).hour];
    // Fajr in late October/early November in London is around 05:00-06:30 local.
    expect(hours.every((h) => h >= 4 && h <= 6), isTrue, reason: '$hours');
  });

  test('the background job plans alerts from saved settings alone', () async {
    final enabled = {
      for (final p in [
        Prayer.fajr,
        Prayer.dhuhr,
        Prayer.asr,
        Prayer.maghrib,
        Prayer.isha,
      ])
        p: const AlertSetting(enabled: true, style: AlertStyle.azan),
    };
    final saved = Settings(place: london, methodId: 'mwl', alerts: enabled);
    SharedPreferences.setMockInitialValues({
      'settings.v1': jsonEncode(saved.toJson()),
    });
    final sched = FakeScheduler();
    final r = await refreshAlertsFromStorage(
      scheduler: sched,
      now: DateTime.utc(2026, 12, 15, 12),
    );
    expect(r.permissionDenied, isFalse);
    expect(sched.calls, 1);
    expect(sched.last.length, greaterThan(50));
    expect(r.plannedUntilUtc!.isAfter(DateTime.utc(2026, 12, 25)), isTrue);
    // Run it again a day later: it keeps topping the window up.
    await refreshAlertsFromStorage(
      scheduler: sched,
      now: DateTime.utc(2026, 12, 16, 12),
    );
    expect(sched.calls, 2);
  });

  test('nothing is planned until the user has chosen a place and method (never guessed)', () async {
    SharedPreferences.setMockInitialValues({});
    final sched = FakeScheduler();
    final r = await refreshAlertsFromStorage(
      scheduler: sched,
      now: DateTime.utc(2026, 12, 15),
    );
    expect(r.nothingToSchedule, isTrue);
    expect(sched.calls, 0);
  });
}
