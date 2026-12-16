import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'app_services.dart';
import 'data/app_database.dart';
import 'features/location/place.dart';
import 'features/notifications/alert_planner.dart';
import 'features/notifications/alert_scheduler.dart';
import 'features/settings/settings.dart';
import 'ui/reader_screen.dart';
import 'ui/search_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/story_screen.dart';
import 'ui/study_sheet.dart';
import 'features/qibla/compass.dart';
import 'ui/qibla_screen.dart';

/// Development aid, never in release builds: `MUSLIM_SCENE=reader flutter run`
/// opens the real app on one screen, with demo settings held in memory only
/// (no saved data is touched). Used to capture real screenshots.
class _NoopScheduler implements AlertScheduler {
  @override
  Future<bool> exactAlarmsAllowed() async => true;
  @override
  Future<void> openExactAlarmSettings() async {}

  @override
  Future<bool> notificationsEnabled() async => false;
  @override
  Future<bool> requestPermissionIfNeeded() async => false;
  @override
  Future<SchedulingReport> replaceAll(
    List<PlannedAlert> plan, {
    required String Function(PlannedAlert) title,
    required String Function(PlannedAlert) body,
  }) async =>
      const SchedulingReport(scheduled: 0, exact: false, supported: false);
}

class _NoCompass implements CompassSource {
  @override
  Stream<double?>? get headings => null;
}

const _ankara = Place(
  name: 'Ankara',
  latitude: 39.93,
  longitude: 32.86,
  timeZone: 'Europe/Istanbul',
);
const _london = Place(
  name: 'London',
  latitude: 51.5074,
  longitude: -0.1278,
  timeZone: 'Europe/London',
);

Future<Widget?> devSceneApp() async {
  if (kReleaseMode) return null;
  final scene = Platform.environment['MUSLIM_SCENE'];
  if (scene == null) return null;
  final dark = Platform.environment['MUSLIM_DARK'] == '1';
  final locale = Platform.environment['MUSLIM_LOCALE']; // 'ar' or null = en
  // Fixed clock so screenshots are reproducible: 14 Dec 2026, 09:00 UTC.
  final now = DateTime.utc(2026, 12, 14, 9, 0);

  var settings = const Settings(
    place: _ankara,
    methodId: 'mwl',
    translationIds: ['en.sahih'],
    lastReadSurah: 2,
    lastReadAyah: 142,
  );
  if (scene == 'home-first') settings = const Settings();
  if (scene == 'qibla') {
    settings = const Settings(
      place: _london,
      methodId: 'mwl',
      translationIds: ['en.sahih'],
    );
  }
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'settings.v1': jsonEncode(settings.toJson()),
  });

  final db = AppDatabase(NativeDatabase.memory());
  if (scene == 'library') {
    for (final (s, a) in [(2, 255), (112, 1), (94, 5)]) {
      await db
          .into(db.bookmarks)
          .insert(
            BookmarksCompanion.insert(
              itemId: 'quran:$s:$a',
              createdAt: DateTime.utc(2026, 12, 13),
            ),
          );
    }
  }
  final services = await AppServices.load(
    db: db,
    scheduler: _NoopScheduler(),
    compass: _NoCompass(),
    now: () => now,
  );

  int tab = switch (scene) {
    'quran' => 1,
    'learn' => 2,
    'prayer' => 3,
    'library' => 4,
    _ => 0,
  };

  Future<void> start(BuildContext context) async {
    Future<void> push(Widget w) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
    final scroll = double.tryParse(Platform.environment['MUSLIM_SCROLL'] ?? '');
    switch (scene) {
      case 'reader':
        push(ReaderScreen(services: services, surah: 112));
      case 'reader-fatiha':
        push(ReaderScreen(services: services, surah: 1));
      case 'study':
        push(ReaderScreen(services: services, surah: 112));
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (context.mounted) {
          showStudy(
            context,
            services,
            services.quran.firstWhere((a) => a.surah == 112 && a.ayah == 2),
          );
        }
      case 'story':
        push(StoryScreen(services: services, initialOffset: scroll ?? 0));
      case 'search':
        push(SearchScreen(services: services, initialQuery: 'patience'));
      case 'settings':
        openSettings(context, services);
      case 'qibla':
        push(QiblaScreen(place: _london, compass: _NoCompass()));
    }
  }

  final app = MuslimApp(
    services: services,
    locale: locale == null ? const Locale('en') : Locale(locale),
    initialTab: tab,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    startup: start,
  );
  final shot = Platform.environment['MUSLIM_SHOT'];
  return shot == null ? app : _ShotHost(path: shot, child: app);
}

/// Renders the running app to a PNG after it has settled, then quits.
class _ShotHost extends StatefulWidget {
  const _ShotHost({required this.path, required this.child});
  final String path;
  final Widget child;

  @override
  State<_ShotHost> createState() => _ShotHostState();
}

class _ShotHostState extends State<_ShotHost> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    final ms =
        int.tryParse(Platform.environment['MUSLIM_SHOT_DELAY'] ?? '') ?? 4500;
    Future<void>.delayed(Duration(milliseconds: ms), _capture);
  }

  Future<void> _capture() async {
    final boundary =
        _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ratio = View.of(context).devicePixelRatio;
    final image = await boundary.toImage(pixelRatio: ratio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(widget.path).writeAsBytes(data!.buffer.asUint8List());
    exit(0);
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: _key, child: widget.child);
}
