import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/app_services.dart';
import 'package:muslim/core/time/timezones.dart';
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/notifications/alert_planner.dart';
import 'package:muslim/features/notifications/alert_scheduler.dart';
import 'package:muslim/features/qibla/compass.dart';
import 'package:muslim/features/settings/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeScheduler implements AlertScheduler {
  List<PlannedAlert> last = const [];
  int calls = 0;
  bool enabled = true;
  bool grantsOnRequest = true;
  bool exact = true;
  @override
  Future<bool> exactAlarmsAllowed() async => exact;
  @override
  Future<void> openExactAlarmSettings() async {}
  @override
  Future<bool> notificationsEnabled() async => enabled;
  @override
  Future<bool> requestPermissionIfNeeded() async {
    if (grantsOnRequest) enabled = true;
    return enabled;
  }

  @override
  Future<SchedulingReport> replaceAll(
    List<PlannedAlert> plan, {
    required String Function(PlannedAlert) title,
    required String Function(PlannedAlert) body,
  }) async {
    last = plan;
    calls++;
    return SchedulingReport(
      scheduled: plan.length,
      exact: true,
      supported: true,
    );
  }
}

class NoCompass implements CompassSource {
  @override
  Stream<double?>? get headings => null;
}

const ankaraPlace = Place(
  name: 'Ankara',
  latitude: 39.93,
  longitude: 32.86,
  timeZone: 'Europe/Istanbul',
);

/// Real bundled data, in-memory database, fake scheduler, fixed clock.
Future<AppServices> testServices({
  Settings? settings,
  DateTime? now,
  FakeScheduler? scheduler,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  SharedPreferences.setMockInitialValues({});
  initTimeZones();
  final store = await SettingsStore.load();
  if (settings != null) await store.update(settings);
  final db = AppDatabase(NativeDatabase.memory());
  return AppServices.load(
    db: db,
    scheduler: scheduler ?? FakeScheduler(),
    compass: NoCompass(),
    settings: store,
    now: () => now ?? DateTime.utc(2026, 12, 14, 9, 0),
  );
}

Future<void> loadFonts() async {
  // Data files that screens read lazily. The asset bundle keeps the FIRST
  // read of a file, so make it here in real time, never inside a test's fake
  // clock (a read started there never completes and the screen spins forever).
  for (final f in [
    'adhkar',
    'worship_guides',
    'fasting_days',
    'prayer_guides',
    'islamic_events',
    'wudu_steps',
    'jumuah',
    'names',
    'zakat',
    'prophets',
    'stories',
    'stories_ar',
    'sahaba_stories_ar',
    'caliphs_stories_ar',
    'women_stories_ar',
    'sahaba_stories',
    'caliphs_stories',
    'women_stories',
    'sahaba',
  ]) {
    await rootBundle.loadString('assets/data/$f.json');
    await rootBundle.loadString('assets/data/$f.sha256');
  }
  // Flutter tests ship only the Ahem test font; load the real ones so text
  // renders (needed for screenshots).
  Future<void> load(String family, String asset) async {
    final loader = FontLoader(family)..addFont(rootBundle.load(asset));
    await loader.load();
  }

  await load('AmiriQuran', 'assets/fonts/amiriquran_AmiriQuran-Regular.ttf');
  await load('Amiri', 'assets/fonts/amiri_Amiri-Regular.ttf');
  Future<void> family(String name, List<String> assets) async {
    final loader = FontLoader(name);
    for (final a in assets) {
      loader.addFont(rootBundle.load(a));
    }
    await loader.load();
  }

  await family('PlexSerif', [
    'assets/fonts/ibmplexserif_IBMPlexSerif-Regular.ttf',
    'assets/fonts/ibmplexserif_IBMPlexSerif-Medium.ttf',
    'assets/fonts/ibmplexserif_IBMPlexSerif-SemiBold.ttf',
  ]);
  await family('PlexSansArabic', [
    'assets/fonts/ibmplexsansarabic_IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/ibmplexsansarabic_IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/ibmplexsansarabic_IBMPlexSansArabic-SemiBold.ttf',
  ]);
  final icons = File(
    '/home/h/development/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final l = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await l.load();
  }
}

/// Loads translations through the real asset bundle ahead of pumping widgets
/// (file IO needs real async, not the test's fake clock).
Future<void> preloadTranslations(AppServices s) async {
  for (final id in bundledTranslationIds) {
    await s.translation(id);
  }
}

/// Drift's live queries schedule a cleanup timer when their widget is
/// removed; unmounting before the test ends lets it finish cleanly.
void unmountOnTearDown(WidgetTester tester) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
