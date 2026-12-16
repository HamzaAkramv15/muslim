import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/core/time/timezones.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/notifications/alert_planner.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/prayer/schedule_service.dart';

void main() {
  setUpAll(initTimeZones);
  final mwl = methods.firstWhere((e) => e.id == 'mwl');
  const ankara = Place(
    name: 'Ankara',
    latitude: 39.93,
    longitude: 32.86,
    timeZone: 'Europe/Istanbul',
  );
  const london = Place(
    name: 'London',
    latitude: 51.5074,
    longitude: -0.1278,
    timeZone: 'Europe/London',
  );
  final all = {
    for (final p in [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ])
      p: const AlertSetting(enabled: true, style: AlertStyle.fiveTick),
  };
  final now = DateTime.utc(2026, 12, 14, 0, 0);

  test('never plans more than the cap, earliest first', () {
    final plan = planAlerts(
      place: ankara,
      method: mwl,
      nowUtc: now,
      settings: all,
      days: 30,
    );
    expect(plan.length, 60);
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].utc.isAfter(plan[i - 1].utc), isTrue);
    }
  });

  test('ids are unique and stable across replans', () {
    final a = planAlerts(
      place: ankara,
      method: mwl,
      nowUtc: now,
      settings: all,
      days: 5,
    );
    final b = planAlerts(
      place: ankara,
      method: mwl,
      nowUtc: now.add(const Duration(minutes: 1)),
      settings: all,
      days: 5,
    );
    expect(a.map((e) => e.id).toSet().length, a.length);
    final common = a
        .map((e) => e.id)
        .toSet()
        .intersection(b.map((e) => e.id).toSet());
    expect(common.length, greaterThan(a.length - 3));
  });

  test('past alerts and disabled prayers are not planned', () {
    final settings = {
      ...all,
      Prayer.fajr: const AlertSetting(enabled: false, style: AlertStyle.silent),
    };
    final plan = planAlerts(
      place: ankara,
      method: mwl,
      nowUtc: DateTime.utc(2026, 12, 14, 12, 0),
      settings: settings,
      days: 2,
    );
    expect(
      plan.every((e) => e.utc.isAfter(DateTime.utc(2026, 12, 14, 12))),
      isTrue,
    );
    expect(plan.any((e) => e.prayer == Prayer.fajr), isFalse);
  });

  test('reminder fires lead minutes before and has its own id', () {
    final s = {
      Prayer.dhuhr: const AlertSetting(
        enabled: true,
        style: AlertStyle.standard,
        reminderMinutes: 15,
      ),
    };
    final plan = planAlerts(
      place: ankara,
      method: mwl,
      nowUtc: now,
      settings: s,
      days: 1,
    );
    final main = plan.firstWhere((e) => !e.isReminder);
    final rem = plan.firstWhere((e) => e.isReminder);
    expect(main.utc.difference(rem.utc).inMinutes, 15);
    expect(main.id, isNot(rem.id));
  });

  test('moving place changes planned instants', () {
    final a = planAlerts(
      place: ankara,
      method: mwl,
      nowUtc: now,
      settings: all,
      days: 1,
    );
    final b = planAlerts(
      place: london,
      method: mwl,
      nowUtc: now,
      settings: all,
      days: 1,
    );
    expect(a.first.utc, isNot(b.first.utc));
  });

  test('ids fit in 31 bits', () {
    final plan = planAlerts(
      place: ankara,
      method: mwl,
      nowUtc: now,
      settings: all,
      days: 3,
    );
    expect(plan.every((e) => e.id > 0 && e.id < 2147483647), isTrue);
  });

  group('Azan voices and the independent five-tick', () {
    final now = DateTime.utc(2026, 12, 14, 0, 0);
    List<PlannedAlert> plan(AlertSetting a) => planAlerts(
      place: ankara,
      method: methods.first,
      nowUtc: now,
      settings: {Prayer.dhuhr: a},
      days: 2,
    );

    test('azan 2 (Refaat) plans the main alert with its own style', () {
      final out = plan(
        const AlertSetting(enabled: true, style: AlertStyle.azanRefaat),
      );
      expect(out, isNotEmpty);
      expect(out.every((a) => a.style == AlertStyle.azanRefaat), isTrue);
    });

    test('five-tick add-on plays exactly one minute before the main sound', () {
      final out = plan(
        const AlertSetting(
          enabled: true,
          style: AlertStyle.azan,
          fiveTick: true,
        ),
      );
      final main = out.where((a) => a.style == AlertStyle.azan).toList();
      final tick = out.where((a) => a.style == AlertStyle.fiveTick).toList();
      expect(tick.length, main.length);
      for (var i = 0; i < main.length; i++) {
        expect(main[i].utc.difference(tick[i].utc), const Duration(minutes: 1));
      }
      expect(
        {for (final a in out) a.id}.length,
        out.length,
        reason: 'ids must be unique',
      );
    });

    test('tick alone (style silent plus tick) is not planned twice; silent main plans nothing extra', () {
      final out = plan(
        const AlertSetting(
          enabled: true,
          style: AlertStyle.silent,
          fiveTick: true,
        ),
      );
      expect(out.every((a) => a.style == AlertStyle.silent), isTrue);
    });

    test('legacy five-tick style still works and gets no duplicate add-on', () {
      final out = plan(
        const AlertSetting(
          enabled: true,
          style: AlertStyle.fiveTick,
          fiveTick: true,
        ),
      );
      expect(out.every((a) => a.style == AlertStyle.fiveTick), isTrue);
    });
  });
}
