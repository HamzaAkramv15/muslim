import 'dart:async';

import 'package:flutter/foundation.dart' show compute;

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/services.dart';

import 'core/time/timezones.dart';
import 'data/app_database.dart';
import 'features/calendar/hijri_date.dart';
import 'features/widget/widget_data.dart';

import 'package:timezone/timezone.dart' as tz;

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

import 'package:shared_preferences/shared_preferences.dart';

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

List<Ayah> _importQuranIsolate((String, String, Map<int, int>) a) =>
    importQuran(text: a.$1, expectedSha256: a.$2, ayahCountsBySurah: a.$3);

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
  Future<ReplanResult> syncAlerts({bool requestPermission = false}) async {
    final s = settings.value;
    final l = _l();
    final result = await _syncAlertsNow(s, l, requestPermission);
    unawaited(syncWidget());
    final until = result.plannedUntilUtc;
    if (until != null && (result.report?.supported ?? false)) {
      try {
        (await SharedPreferences.getInstance()).setString(
          _planKey,
          '${AlertCoordinator.fingerprint(s)}#${until.millisecondsSinceEpoch}',
        );
      } catch (_) {}
    }
    return result;
  }

  /// Writes the next-prayer widget data (Android home-screen widget). Never
  /// throws: a missing place or a platform without the widget is simply skipped.
  Future<void> syncWidget() async {
    try {
      final s = settings.value;
      if (s.place == null || s.method == null) return;
      final l = _l();
      final nowLocal = tz.TZDateTime.from(
        now().toUtc(),
        locationFor(s.place!.timeZone),
      );
      final json = buildWidgetJson(
        place: s.place!,
        method: s.method!,
        asr: s.asr,
        localToday: DateTime(nowLocal.year, nowLocal.month, nowLocal.day),
        names: {
          'fajr': l.prayerFajr,
          'dhuhr': l.prayerDhuhr,
          'asr': l.prayerAsr,
          'maghrib': l.prayerMaghrib,
          'isha': l.prayerIsha,
        },
        nextLabel: l.nextPrayer,
        isRamadan: isRamadanOn,
      );
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(widgetPrefsKey) != json) {
        await prefs.setString(widgetPrefsKey, json);
        await _widgetChannel.invokeMethod<void>('refresh');
      }
    } catch (_) {}
  }

  static const _widgetChannel = MethodChannel('muslim/widget');

  static const _planKey = 'alerts.plan.v1';

  /// True when the alerts already planned are for exactly these settings and
  /// reach more than ten days ahead, so launching the app has no need to cancel
  /// and set up hundreds of alarms again (that work competed with the first
  /// screens).
  Future<bool> _planIsFresh() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(_planKey);
      if (saved == null) return false;
      final cut = saved.lastIndexOf('#');
      if (cut < 0) return false;
      final until = DateTime.fromMillisecondsSinceEpoch(
        int.parse(saved.substring(cut + 1)),
        isUtc: true,
      );
      return saved.substring(0, cut) ==
              AlertCoordinator.fingerprint(settings.value) &&
          until.difference(now().toUtc()) > const Duration(days: 10);
    } catch (_) {
      return false;
    }
  }

  Future<ReplanResult> _syncAlertsNow(
    Settings s,
    AppLocalizations l,
    bool requestPermission,
  ) {
    return _coordinator.replan(
      settings: s,
      nowUtc: now().toUtc(),
      requestPermission: requestPermission,
      title: (a) => switch (a.prayer.name) {
        'fajr' => l.prayerFajr,
        'sunrise' => l.prayerSunrise,
        'dhuhr' =>
          tz.TZDateTime.from(a.utc, locationFor(s.place!.timeZone)).weekday ==
                  DateTime.friday
              ? l.prayerJumuah
              : l.prayerDhuhr,
        'asr' => l.prayerAsr,
        'maghrib' => l.prayerMaghrib,
        _ => l.prayerIsha,
      },
      body: (a) => s.place!.name,
    );
  }

  /// Re-plans now (app launch) and whenever place, method, Asr, Ramadan or
  /// alert settings change.
  void startAlertSync({Duration initialDelay = Duration.zero}) {
    _lastFingerprint = AlertCoordinator.fingerprint(settings.value);
    _syncQueue = _syncQueue
        .then((_) async {
          if (initialDelay > Duration.zero) {
            await Future<void>.delayed(initialDelay);
          }
          if (await _planIsFresh()) {
            unawaited(syncWidget());
            return;
          }
          await syncAlerts();
        })
        .then((_) {});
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

  var _metaQueue = Future<void>.value();
  final _metas = <String, Future<TranslationMeta?>>{};

  /// Name and translator of a bundled translation without parsing its verses.
  /// Reads one file at a time so a list of ten never starts ten loads at once.
  Future<TranslationMeta?> translationMeta(String id) {
    final cached = _translations[id];
    if (cached != null) return Future.value(cached.meta);
    return _metas[id] ??= () {
      final done = _metaQueue.then((_) async {
        try {
          return parseTranslationMeta(await loadTranslationText(id));
        } catch (_) {
          return null;
        }
      });
      _metaQueue = done.then((_) {});
      return done;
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
    // The checksum, the verse parse and the 4 MB city list are heavy for the
    // main thread; they run side by side in background isolates.
    final citiesFuture = rootBundle
        .loadString('assets/data/cities.tsv', cache: false)
        .then((tsv) => compute(CityIndex.parse, tsv));
    final quranFuture = compute(_importQuranIsolate, (text, sha, counts));
    final quran = await quranFuture;
    final cities = await citiesFuture;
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
      loadTranslationText: (id) => rootBundle.loadString(
        'assets/data/translations/$id.txt',
        cache: false,
      ),
    );
  }
}
