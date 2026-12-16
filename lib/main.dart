import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'app_services.dart';
import 'core/time/timezones.dart';
import 'dev_scene_stub.dart' if (dart.library.io) 'dev_scene.dart';
import 'data/app_database.dart';
import 'features/audio/downloader.dart';
import 'features/notifications/alert_scheduler.dart';
import 'features/notifications/background_refresh.dart';
import 'features/quran/quran_importer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initTimeZones();
  // Linux and Windows have no native just_audio engine; media_kit provides it.
  // Android, iOS, macOS and web use just_audio's own implementations.
  JustAudioMediaKit.ensureInitialized(linux: true, windows: true);
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, asset) in [
      ('Amiri', 'assets/fonts/amiri_OFL.txt'),
      ('Amiri Quran', 'assets/fonts/amiriquran_OFL.txt'),
      ('IBM Plex Serif', 'assets/fonts/ibmplexserif_OFL.txt'),
      ('IBM Plex Sans Arabic', 'assets/fonts/ibmplexsansarabic_OFL.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        pkg,
      ], await rootBundle.loadString(asset));
    }
  });
  // Paint something calm straight away and fade into the app when it is ready,
  // instead of a blank screen followed by a sudden jump.
  runApp(BootGate(boot: _boot()));
}

Future<Widget> _boot() async {
  final scene = await devSceneApp();
  if (scene != null) return scene;
  try {
    final db = AppDatabase(
      driftDatabase(
        name: 'muslim',
        // Web needs these two files in web/ (see docs/sources/registry.yaml,
        // ids drift-web-sqlite3-wasm and drift-web-worker).
        web: DriftWebOptions(
          sqlite3Wasm: Uri.parse('sqlite3.wasm'),
          driftWorker: Uri.parse('drift_worker.js'),
        ),
      ),
    );
    AudioDownloader? downloader;
    try {
      final dir = await getApplicationDocumentsDirectory();
      downloader = AudioDownloader(
        client: http.Client(),
        root: Directory('${dir.path}/audio'),
      );
    } catch (_) {
      downloader = null; // web has no documents directory
    }
    final services = await AppServices.load(
      db: db,
      scheduler: LocalNotificationScheduler(),
      downloader: downloader,
    );
    // Alert planning waits until the first screens are on and settled.
    services.startAlertSync(initialDelay: const Duration(seconds: 8));
    // The user's translations are parsed a little later, off the opening frames.
    unawaited(
      Future<void>.delayed(
        const Duration(seconds: 3),
        services.prewarmTranslations,
      ),
    );
    unawaited(registerAlertRefresh());
    return MuslimApp(services: services);
  } on QuranImportError catch (e) {
    return DataErrorApp(message: e.message);
  }
}
