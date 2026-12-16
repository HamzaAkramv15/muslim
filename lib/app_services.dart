import 'dart:async';

import 'package:flutter/foundation.dart' show compute;

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/services.dart';

import 'data/app_database.dart';
import 'features/audio/downloader.dart';
import 'features/hadith/hadith_data.dart';
import 'features/audio/reciters.dart';
import 'features/location/city_search.dart';
import 'features/notifications/alert_coordinator.dart';
import 'l10n/app_localizations.dart';
import 'features/qibla/compass.dart';
import 'features/notifications/alert_scheduler.dart';
import 'features/quran/quran_importer.dart';
import 'features/quran/surah_info.dart';
import 'features/search/quran_search.dart';
import 'features/quran/translation_importer.dart';
import 'features/settings/settings.dart';

/// Translation ids bundled in assets/data/translations (registry
/// `tanzil-translations`). The file footer supplies translator attribution.
const bundledTranslationIds = [
  'en.sahih',
  'en.pickthall',
  'tr.diyanet',
  'ur.jalandhry',
  'id.indonesian',
  'fr.hamidullah',
  'de.aburida',
  'es.cortes',
  'bn.bengali',
  'ru.kuliev',
];

/// Everything the screens need. Built once at start-up; any failed integrity
/// check throws and the app shows an error instead of partial data.
Translation _parseTranslation((String, Set<String>) a) =>
    importTranslation(text: a.$1, expectedVerseKeys: a.$2);

class AppServices {
  AppServices({
    required this.settings,
    required this.quran,
    required this.counts,
    required this.surahs,
    required this.juzs,
    required this.cities,
    required this.db,
    required this.scheduler,
    required this.loadTranslationText,
    this.downloader,
    this.hadith,
    CompassSource? compass,
    DateTime Function()? now,
  }) : compass = compass ?? DeviceCompass(),
       now = now ?? DateTime.now;

  final SettingsStore settings;
  final List<Ayah> quran;
  final Map<int, int> counts;
  final List<SurahInfo> surahs;
  final List<JuzInfo> juzs;
  late final QuranSearch search = QuranSearch(quran: quran, surahs: surahs);
  final CityIndex cities;
  final AppDatabase db;
  final AlertScheduler scheduler;
  final AudioDownloader? downloader;
  final HadithLibrary? hadith;
  final CompassSource compass;
  final DateTime Function() now;

  /// Returns the raw text of a bundled translation file.
  final Future<String> Function(String id) loadTranslationText;

  late final AlertCoordinator _coordinator = AlertCoordinator(scheduler);
  String? _lastFingerprint;
  Future<void> _syncQueue = Future.value();

  AppLocalizations _l() => lookupAppLocalizations(
    Locale(
      settings.value.contentLocaleCode ??
          settings.value.localeCode ??
          PlatformDispatcher.instance.locale.languageCode,
    ),
  );

  /// Plans prayer alerts from the current settings. The permission prompt is
  /// shown only when [requestPermission] is true (the user pressed Save).
  Future<ReplanResult> syncAlerts({bool requestPermission = false}) {
    final s = settings.value;
    final l = _l();
    return _coordinator.replan(
      settings: s,
      nowUtc: now().toUtc(),
      requestPermission: requestPermission,
      title: (a) => switch (a.prayer.name) {
        'fajr' => l.prayerFajr,
        'sunrise' => l.prayerSunrise,
        'dhuhr' => l.prayerDhuhr,
        'asr' => l.prayerAsr,
        'maghrib' => l.prayerMaghrib,
        _ => l.prayerIsha,
      },
      body: (a) => s.place!.name,
    );
  }

  /// Re-plans now (app launch) and whenever place, method, Asr, Ramadan or
  /// alert settings change.
  void startAlertSync() {
    _lastFingerprint = AlertCoordinator.fingerprint(settings.value);
    _syncQueue = _syncQueue.then((_) => syncAlerts()).then((_) {});
    settings.addListener(() {
      final f = AlertCoordinator.fingerprint(settings.value);
      if (f == _lastFingerprint) return;
      _lastFingerprint = f;
      _syncQueue = _syncQueue.then((_) => syncAlerts()).then((_) {});
    });
  }

  /// Completes when queued alert planning has finished (tests).
  Future<void> alertSyncIdle() => _syncQueue;

  final _translations = <String, Translation>{};
  late final Set<String> _verseKeys = {
    for (final a in quran) '${a.surah}:${a.ayah}',
  };

  String get basmala => quran.first.text;

  /// A translation already in memory, or null. Lets screens show it on the
  /// very first frame instead of waiting.
  Translation? cachedTranslation(String id) => _translations[id];

  final _loading = <String, Future<Translation>>{};

  /// Parses the 6,236-verse file in a background isolate so the screen never
  /// freezes while it is read; each file is parsed once and kept.
  Future<Translation> translation(String id) {
    final cached = _translations[id];
    if (cached != null) return Future.value(cached);
    return _loading[id] ??= () async {
      final text = await loadTranslationText(id);
      final t = await compute(_parseTranslation, (text, _verseKeys));
      return _translations[id] = t;
    }();
  }

  /// Gets the user's translations ready in the background right after launch.
  void prewarmTranslations() {
    for (final id in settings.value.translationIds) {
      unawaited(translation(id));
    }
  }

  /// Loads and verifies the bundled data. Throws [QuranImportError] when the
  /// Quran file does not match its pinned checksum or counts.
  static Future<AppServices> load({
    required AppDatabase db,
    required AlertScheduler scheduler,
    AudioDownloader? downloader,
    CompassSource? compass,
    DateTime Function()? now,
    SettingsStore? settings,
  }) async {
    try {
      await loadReciterCatalogue(rootBundle);
    } catch (_) {
      // The built-in reciters still work without the extra catalogue.
    }
    final xml = await rootBundle.loadString('assets/data/quran-data.xml');
    final counts = ayahCountsFromMetadataXml(xml);
    final text = await rootBundle.loadString('assets/data/quran-uthmani.txt');
    final sha = (await rootBundle.loadString(
      'assets/data/quran-uthmani.sha256',
    )).trim();
    final quran = importQuran(
      text: text,
      expectedSha256: sha,
      ayahCountsBySurah: counts,
    );
    final cities = CityIndex.parse(
      await rootBundle.loadString('assets/data/cities.tsv'),
    );
    HadithLibrary? hadith;
    try {
      hadith = await HadithLibrary.load(
        rootBundle,
        root: downloader?.root.parent,
      );
    } catch (_) {
      hadith = null; // the rest of the app works without it
    }
    return AppServices(
      hadith: hadith,
      settings: settings ?? await SettingsStore.load(),
      quran: quran,
      counts: counts,
      surahs: surahsFromMetadataXml(xml),
      juzs: juzsFromMetadataXml(xml),
      cities: cities,
      db: db,
      scheduler: scheduler,
      downloader: downloader,
      compass: compass,
      now: now,
      loadTranslationText: (id) =>
          rootBundle.loadString('assets/data/translations/$id.txt'),
    );
  }
}
