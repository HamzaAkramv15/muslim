import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

import '../calendar/hijri_date.dart';
import '../settings/settings.dart';
import 'alert_planner.dart';
import 'alert_scheduler.dart';

class ReplanResult {
  const ReplanResult({
    this.scheduled = 0,
    this.plannedUntilUtc,
    this.permissionDenied = false,
    this.nothingToSchedule = false,
    this.report,
  });
  final int scheduled;

  /// The last planned alert; alerts stop after this unless the app is opened,
  /// which plans the next window.
  final DateTime? plannedUntilUtc;
  final bool permissionDenied;
  final bool nothingToSchedule;
  final SchedulingReport? report;
}

/// Decides what to schedule from the settings and applies it. One place for
/// all alert planning, so launch, settings changes and the Save button agree.
class AlertCoordinator {
  AlertCoordinator(this.scheduler);
  final AlertScheduler scheduler;

  /// Only the fields that change which alerts exist. Reading position,
  /// text size and similar never trigger a re-plan.
  static String fingerprint(Settings s) => [
        s.place == null
            ? ''
            : '${s.place!.latitude},${s.place!.longitude},${s.place!.timeZone}',
        s.methodId ?? '',
        s.asr.name,
        for (final e in s.alerts.entries)
          '${e.key.name}:${e.value.enabled}:${e.value.style.name}:${e.value.reminderMinutes}',
      ].join('|');

  Future<ReplanResult> replan({
    required Settings settings,
    required DateTime nowUtc,
    required String Function(PlannedAlert) title,
    required String Function(PlannedAlert) body,
    bool requestPermission = false,
  }) async {
    final anyEnabled = settings.alerts.values.any((a) => a.enabled);
    if (settings.place == null || settings.method == null || !anyEnabled) {
      return const ReplanResult(nothingToSchedule: true);
    }
    var allowed = await scheduler.notificationsEnabled();
    if (!allowed && requestPermission) {
      allowed = await scheduler.requestPermissionIfNeeded();
    }
    if (!allowed) return const ReplanResult(permissionDenied: true);
    final plan = planAlerts(
      place: settings.place!,
      method: settings.method!,
      nowUtc: nowUtc,
      settings: settings.alerts,
      asr: settings.asr,
      isRamadan: isRamadanOn,
      // Android can hold about 500 alarms; plan up to 300 (about a month) so a
      // missed background refresh still leaves weeks of alerts. iOS keeps
      // only 64, so it stays at the default.
      days: defaultTargetPlatform == TargetPlatform.android ? 40 : 14,
      cap: defaultTargetPlatform == TargetPlatform.android ? 300 : maxPlannedAlerts,
    );
    final report = await scheduler.replaceAll(plan, title: title, body: body);
    return ReplanResult(
      scheduled: report.scheduled,
      plannedUntilUtc: plan.isEmpty ? null : plan.last.utc,
      report: report,
    );
  }
}
