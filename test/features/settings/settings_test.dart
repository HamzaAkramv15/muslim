import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/notifications/alert_planner.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/prayer/schedule_service.dart';
import 'package:muslim/features/settings/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  ramadanSettingTests();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'defaults never pick a calculation method or a place for the user',
    () async {
      final s = await SettingsStore.load();
      expect(s.value.methodId, isNull);
      expect(s.value.place, isNull);
      expect(s.value.asr, AsrMethod.standard);
      expect(s.value.translationIds, ['en.sahih']);
    },
  );

  test('settings survive a save and reload', () async {
    final store = await SettingsStore.load();
    await store.update(
      store.value.copyWith(
        localeCode: 'ar',
        methodId: 'mwl',
        asr: AsrMethod.hanafi,
        place: const Place(
          name: 'Makkah',
          latitude: 21.42664,
          longitude: 39.82563,
          timeZone: 'Asia/Riyadh',
        ),
        translationIds: const ['en.sahih', 'tr.diyanet'],
        alerts: {
          Prayer.fajr: const AlertSetting(
            enabled: true,
            style: AlertStyle.fiveTick,
          ),
        },
      ),
    );
    final again = await SettingsStore.load();
    expect(again.value.localeCode, 'ar');
    expect(again.value.methodId, 'mwl');
    expect(again.value.asr, AsrMethod.hanafi);
    expect(again.value.place!.timeZone, 'Asia/Riyadh');
    expect(again.value.translationIds, ['en.sahih', 'tr.diyanet']);
    expect(again.value.alerts[Prayer.fajr]!.style, AlertStyle.fiveTick);
  });

  test(
    'an unknown saved method id is dropped, not replaced silently',
    () async {
      SharedPreferences.setMockInitialValues({
        'settings.v1': '{"methodId":"made-up"}',
      });
      final s = await SettingsStore.load();
      expect(s.value.methodId, isNull);
    },
  );

  test(
    'corrupt stored settings fall back to defaults without crashing',
    () async {
      SharedPreferences.setMockInitialValues({'settings.v1': '{not json'});
      final s = await SettingsStore.load();
      expect(s.value.localeCode, isNull);
    },
  );

  test('a saved Azan 2 (Makkah) alert falls back to Azan 1', () {
    final s = Settings.fromJson({
      'alerts': {
        'fajr': {'enabled': true, 'style': 'azan2'},
      },
    });
    expect(s.alerts[Prayer.fajr]?.style, AlertStyle.azan);
    expect(s.alerts[Prayer.fajr]?.enabled, isTrue);
  });
}

void ramadanSettingTests() {
  test('Ramadan mode is off by default and survives reload', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SettingsStore.load();
    expect(store.value.ramadan, isFalse);
    await store.update(store.value.copyWith(ramadan: true));
    expect((await SettingsStore.load()).value.ramadan, isTrue);
  });
}
