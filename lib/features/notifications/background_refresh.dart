import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'package:timezone/timezone.dart' as tz;

import '../../core/time/timezones.dart';
import '../../l10n/app_localizations.dart';
import '../settings/settings.dart';
import 'alert_coordinator.dart';
import 'alert_scheduler.dart';

const _uniqueName = 'prayer-alert-refresh';

/// Plans prayer alerts from the saved settings alone (no screen needed). It
/// is what the background job runs, so alerts keep being scheduled for new
/// days whether or not the app is ever opened again, and daylight saving time
/// is handled because every day is computed with that day's own offset.
Future<ReplanResult> refreshAlertsFromStorage({
  AlertScheduler? scheduler,
  DateTime? now,
}) async {
  initTimeZones();
  final s = (await SettingsStore.load()).value;
  final l = lookupAppLocalizations(
    Locale(s.contentLocaleCode ?? s.localeCode ?? 'en'),
  );
  return AlertCoordinator(scheduler ?? LocalNotificationScheduler()).replan(
    settings: s,
    nowUtc: (now ?? DateTime.now()).toUtc(),
    title: (a) => switch (a.prayer.name) {
      'fajr' => l.prayerFajr,
      'sunrise' => l.prayerSunrise,
      'dhuhr' =>
        s.place != null &&
                tz.TZDateTime.from(
                      a.utc,
                      locationFor(s.place!.timeZone),
                    ).weekday ==
                    DateTime.friday
            ? l.prayerJumuah
            : l.prayerDhuhr,
      'asr' => l.prayerAsr,
      'maghrib' => l.prayerMaghrib,
      _ => l.prayerIsha,
    },
    body: (a) => s.place?.name ?? '',
  );
}

@pragma('vm:entry-point')
void alertRefreshDispatcher() {
  Workmanager().executeTask((task, input) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await refreshAlertsFromStorage();
      return true;
    } catch (_) {
      return false; // WorkManager retries with back-off
    }
  });
}

/// Android: re-plan every 12 hours in the background, and again after the
/// phone restarts or the time zone changes. (iOS cannot run reliable
/// background jobs for this, so it relies on its rolling window and on the
/// app being opened.)
Future<void> registerAlertRefresh() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await Workmanager().initialize(alertRefreshDispatcher);
    await Workmanager().registerPeriodicTask(
      _uniqueName,
      _uniqueName,
      frequency: const Duration(hours: 12),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 15),
    );
  } catch (_) {
    // Never let a background-job problem stop the app from starting.
  }
}
