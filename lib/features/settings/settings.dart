import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../location/place.dart';
import '../notifications/alert_planner.dart';
import '../prayer/methods.dart';
import '../prayer/schedule_service.dart';

/// All user choices. Anything religious (method, Asr, school) is null/explicit
/// until the user picks it: the app never changes these silently.
@immutable
class Settings {
  const Settings({
    this.localeCode,
    this.contentLocaleCode,
    this.methodId,
    this.asr = AsrMethod.standard,
    this.place,
    this.translationIds = const ['en.sahih'],
    this.alerts = const {},
    this.arabicFontScale = 1.0,
    this.reciterId,
    this.lastReadSurah,
    this.lastReadAyah,
    this.ramadan = false,
    this.showTranslations = true,
    this.themeMode = 'system',
    this.transitions = true,
    this.stopSurah,
    this.stopAyah,
  });

  final String? localeCode; // null = follow device

  /// Language for the Quran, prayers and names (surah, reciter, hadith book).
  /// null = same as the menus.
  final String? contentLocaleCode;
  final String? methodId; // null = not chosen yet
  final AsrMethod asr;
  final Place? place;
  final List<String> translationIds;
  final Map<Prayer, AlertSetting> alerts;
  final double arabicFontScale;
  final String? reciterId;
  final int? lastReadSurah;
  final int? lastReadAyah;

  /// Manual switch: the app does not detect Ramadan yet (no sourced Hijri
  /// data). Used for the Umm al-Qura Isha adjustment.
  final bool ramadan;
  final bool showTranslations;

  /// Page and sheet transitions; off means everything opens instantly.
  final bool transitions;

  /// The "stop sign": where the reader put a marker to remember where they
  /// stopped. Separate from the automatic last-read place and from bookmarks.
  final int? stopSurah;
  final int? stopAyah;
  (int, int)? get stop =>
      stopSurah == null || stopAyah == null ? null : (stopSurah!, stopAyah!);

  /// 'system' (follow the phone), 'light' or 'dark'.
  final String themeMode;

  /// (surah, ayah) where the user last read or played, if any.
  (int, int)? get lastRead =>
      lastReadSurah == null ? null : (lastReadSurah!, lastReadAyah ?? 1);

  CalculationMethod? get method => methodId == null
      ? null
      : methods.where((m) => m.id == methodId).firstOrNull;

  /// copyWith cannot clear a value; language follow-device needs null.
  Settings _withLanguages(String? menu, String? content) => Settings(
    localeCode: menu,
    contentLocaleCode: content,
    methodId: methodId,
    asr: asr,
    place: place,
    translationIds: translationIds,
    alerts: alerts,
    arabicFontScale: arabicFontScale,
    reciterId: reciterId,
    lastReadSurah: lastReadSurah,
    lastReadAyah: lastReadAyah,
    ramadan: ramadan,
    showTranslations: showTranslations,
    themeMode: themeMode,
    transitions: transitions,
    stopSurah: stopSurah,
    stopAyah: stopAyah,
  );

  /// Sets or clears (null) the stop sign. copyWith cannot clear a value.
  Settings withStop(int? surah, int? ayah) => Settings(
    localeCode: localeCode,
    contentLocaleCode: contentLocaleCode,
    methodId: methodId,
    asr: asr,
    place: place,
    translationIds: translationIds,
    alerts: alerts,
    arabicFontScale: arabicFontScale,
    reciterId: reciterId,
    lastReadSurah: lastReadSurah,
    lastReadAyah: lastReadAyah,
    ramadan: ramadan,
    showTranslations: showTranslations,
    themeMode: themeMode,
    transitions: transitions,
    stopSurah: surah,
    stopAyah: ayah,
  );

  Settings withLocale(String? code) => _withLanguages(code, contentLocaleCode);
  Settings withContentLocale(String? code) => _withLanguages(localeCode, code);

  Settings copyWith({
    String? localeCode,
    String? contentLocaleCode,
    String? methodId,
    AsrMethod? asr,
    Place? place,
    List<String>? translationIds,
    Map<Prayer, AlertSetting>? alerts,
    double? arabicFontScale,
    String? reciterId,
    int? lastReadSurah,
    int? lastReadAyah,
    bool? ramadan,
    bool? showTranslations,
    String? themeMode,
    bool? transitions,
  }) => Settings(
    localeCode: localeCode ?? this.localeCode,
    contentLocaleCode: contentLocaleCode ?? this.contentLocaleCode,
    methodId: methodId ?? this.methodId,
    asr: asr ?? this.asr,
    place: place ?? this.place,
    translationIds: translationIds ?? this.translationIds,
    alerts: alerts ?? this.alerts,
    arabicFontScale: arabicFontScale ?? this.arabicFontScale,
    reciterId: reciterId ?? this.reciterId,
    lastReadSurah: lastReadSurah ?? this.lastReadSurah,
    lastReadAyah: lastReadAyah ?? this.lastReadAyah,
    ramadan: ramadan ?? this.ramadan,
    showTranslations: showTranslations ?? this.showTranslations,
    themeMode: themeMode ?? this.themeMode,
    transitions: transitions ?? this.transitions,
    stopSurah: stopSurah,
    stopAyah: stopAyah,
  );

  Map<String, Object?> toJson() => {
    'localeCode': localeCode,
    'contentLocaleCode': contentLocaleCode,
    'methodId': methodId,
    'asr': asr.name,
    'place': place == null
        ? null
        : {
            'name': place!.name,
            'lat': place!.latitude,
            'lon': place!.longitude,
            'tz': place!.timeZone,
          },
    'translationIds': translationIds,
    'alerts': {
      for (final e in alerts.entries)
        e.key.name: {
          'enabled': e.value.enabled,
          'style': e.value.style.name,
          'reminder': e.value.reminderMinutes,
          'fiveTick': e.value.fiveTick,
        },
    },
    'arabicFontScale': arabicFontScale,
    'reciterId': reciterId,
    'lastReadSurah': lastReadSurah,
    'lastReadAyah': lastReadAyah,
    'ramadan': ramadan,
    'showTranslations': showTranslations,
    'themeMode': themeMode,
    'transitions': transitions,
    'stopSurah': stopSurah,
    'stopAyah': stopAyah,
  };

  static Settings fromJson(Map<String, Object?> j) {
    final methodId = j['methodId'] as String?;
    final known = methods.any((m) => m.id == methodId);
    final p = j['place'] as Map<String, Object?>?;
    final alerts = <Prayer, AlertSetting>{};
    (j['alerts'] as Map<String, Object?>? ?? {}).forEach((k, v) {
      final prayer = Prayer.values.where((e) => e.name == k).firstOrNull;
      final m = v as Map<String, Object?>;
      // Azan 2 (Makkah) was removed: saved settings fall back to Azan 1.
      final styleName = m['style'] == 'azan2' ? 'azan' : m['style'];
      final style = AlertStyle.values
          .where((e) => e.name == styleName)
          .firstOrNull;
      if (prayer != null && style != null) {
        alerts[prayer] = AlertSetting(
          enabled: m['enabled'] == true,
          style: style,
          reminderMinutes: m['reminder'] as int?,
          fiveTick: m['fiveTick'] == true,
        );
      }
    });
    return Settings(
      localeCode: j['localeCode'] as String?,
      contentLocaleCode: j['contentLocaleCode'] as String?,
      methodId: known ? methodId : null,
      asr:
          AsrMethod.values.where((e) => e.name == j['asr']).firstOrNull ??
          AsrMethod.standard,
      place: p == null
          ? null
          : Place(
              name: p['name'] as String,
              latitude: (p['lat'] as num).toDouble(),
              longitude: (p['lon'] as num).toDouble(),
              timeZone: p['tz'] as String,
            ),
      translationIds:
          (j['translationIds'] as List?)?.cast<String>() ?? const ['en.sahih'],
      alerts: alerts,
      arabicFontScale: (j['arabicFontScale'] as num?)?.toDouble() ?? 1.0,
      reciterId: j['reciterId'] as String?,
      lastReadSurah: j['lastReadSurah'] as int?,
      lastReadAyah: j['lastReadAyah'] as int?,
      ramadan: j['ramadan'] == true,
      showTranslations: j['showTranslations'] != false,
      transitions: j['transitions'] != false,
      stopSurah: j['stopSurah'] as int?,
      stopAyah: j['stopAyah'] as int?,
      themeMode: const {'light', 'dark'}.contains(j['themeMode'])
          ? j['themeMode'] as String
          : 'system',
    );
  }
}

class SettingsStore extends ChangeNotifier {
  SettingsStore._(this._prefs, this.value);
  final SharedPreferences _prefs;
  Settings value;

  static const _key = 'settings.v1';

  static Future<SettingsStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    var s = const Settings();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        s = Settings.fromJson(jsonDecode(raw) as Map<String, Object?>);
      } catch (_) {
        s = const Settings(); // corrupt data: start clean, never crash
      }
    }
    return SettingsStore._(prefs, s);
  }

  Future<void> update(Settings next) async {
    value = next;
    notifyListeners();
    await _prefs.setString(_key, jsonEncode(next.toJson()));
  }
}
