import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/notifications/alert_planner.dart';
import 'package:muslim/features/prayer/schedule_service.dart';
import 'package:muslim/features/settings/settings.dart';

import '../../support/test_services.dart';

Map<Prayer, AlertSetting> five() => {
  for (final p in [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ])
    p: const AlertSetting(enabled: true, style: AlertStyle.fiveTick),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final withAlerts = Settings(
    place: ankaraPlace,
    methodId: 'mwl',
    alerts: five(),
  );

  test(
    'launching with saved alerts plans them and reports the end date',
    () async {
      final sched = FakeScheduler();
      final s = await testServices(settings: withAlerts, scheduler: sched);
      final r = await s.syncAlerts();
      expect(r.scheduled, 200);
      expect(sched.last.length, 200);
      expect(r.plannedUntilUtc, sched.last.last.utc);
      expect(r.permissionDenied, isFalse);
    },
  );

  test('changing place re-plans with the new places times', () async {
    final sched = FakeScheduler();
    final s = await testServices(settings: withAlerts, scheduler: sched);
    s.startAlertSync();
    await s.alertSyncIdle();
    final before = sched.last.first.utc;
    await s.settings.update(
      s.settings.value.copyWith(
        place: const Place(
          name: 'London',
          latitude: 51.5074,
          longitude: -0.1278,
          timeZone: 'Europe/London',
        ),
      ),
    );
    await s.alertSyncIdle();
    expect(sched.last.first.utc, isNot(before));
  });

  test('unrelated settings changes do not re-plan', () async {
    final sched = FakeScheduler();
    final s = await testServices(settings: withAlerts, scheduler: sched);
    s.startAlertSync();
    await s.alertSyncIdle();
    final calls = sched.calls;
    await s.settings.update(
      s.settings.value.copyWith(lastReadSurah: 2, lastReadAyah: 5),
    );
    await s.settings.update(s.settings.value.copyWith(arabicFontScale: 1.2));
    await s.alertSyncIdle();
    expect(sched.calls, calls);
  });

  test(
    'changing the method re-plans (Ramadan is automatic, not a setting)',
    () async {
      final sched = FakeScheduler();
      final s = await testServices(settings: withAlerts, scheduler: sched);
      s.startAlertSync();
      await s.alertSyncIdle();
      final calls = sched.calls;
      await s.settings.update(s.settings.value.copyWith(methodId: 'karachi'));
      await s.alertSyncIdle();
      await s.settings.update(s.settings.value.copyWith(asr: AsrMethod.hanafi));
      await s.alertSyncIdle();
      expect(sched.calls, calls + 2);
    },
  );

  test('denied notifications schedule nothing and say so', () async {
    final sched = FakeScheduler()
      ..enabled = false
      ..grantsOnRequest = false;
    final s = await testServices(settings: withAlerts, scheduler: sched);
    final r = await s.syncAlerts(requestPermission: true);
    expect(r.permissionDenied, isTrue);
    expect(r.scheduled, 0);
    expect(sched.calls, 0);
  });

  test('launch does not ask for permission by itself', () async {
    final sched = FakeScheduler()
      ..enabled = false
      ..grantsOnRequest = true;
    final s = await testServices(settings: withAlerts, scheduler: sched);
    final r = await s.syncAlerts();
    expect(r.permissionDenied, isTrue);
    expect(sched.enabled, isFalse, reason: 'no prompt at launch');
  });

  test('no place or method means nothing is scheduled', () async {
    final sched = FakeScheduler();
    final s = await testServices(
      settings: Settings(alerts: five()),
      scheduler: sched,
    );
    final r = await s.syncAlerts();
    expect(r.scheduled, 0);
    expect(r.nothingToSchedule, isTrue);
  });
}
