import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'alert_planner.dart';

/// Result of applying a plan. Never claim alerts will fire: the OS can still
/// delay or drop them (battery limits, revoked exact-alarm permission).
class SchedulingReport {
  const SchedulingReport({
    required this.scheduled,
    required this.exact,
    required this.supported,
    this.note,
  });
  final int scheduled;
  final bool exact;
  final bool supported;
  final String? note;
}

abstract class AlertScheduler {
  /// Whether the OS currently lets this app show notifications.
  Future<bool> notificationsEnabled();

  /// Asks for notification permission (and exact alarms on Android) when the
  /// user saves alert settings, never at launch. Returns whether granted.
  Future<bool> requestPermissionIfNeeded();

  Future<SchedulingReport> replaceAll(
    List<PlannedAlert> plan, {
    required String Function(PlannedAlert) title,
    required String Function(PlannedAlert) body,
  });

  /// Android: whether alerts are allowed to fire at the exact minute. When
  /// false the system may delay them by up to an hour.
  Future<bool> exactAlarmsAllowed() async => true;

  /// Opens the system screen where the user allows exact alarms.
  Future<void> openExactAlarmSettings() async {}
}

/// flutter_local_notifications adapter (registry `flutter-local-notifications`).
/// Needs device testing on Android and iOS: reboot, DST change, location
/// change, denied exact-alarm permission. Not verifiable on this build host.
/// Wait, buzz, pause, buzz ... five buzzes (milliseconds).
final fiveVibrationPattern = Int64List.fromList([
  0,
  300,
  220,
  300,
  220,
  300,
  220,
  300,
  220,
  300,
]);

class LocalNotificationScheduler implements AlertScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const _fiveTickSound = 'five_tick';
  static const _azanSound = 'azan_default';
  static const _azan2Sound = 'azan_2';
  static const _azanRefaatSound = 'azan_refaat';

  /// The plugin implements zonedSchedule for Android, iOS and macOS only
  /// (registry `flutter-local-notifications`); Linux, Windows and web have no
  /// scheduled alerts and the app says so.
  bool get _platformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> init() async {
    if (_ready || !_platformSupported) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
    _ready = true;
  }

  @override
  Future<bool> notificationsEnabled() async {
    if (!_platformSupported) return false;
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null)
      return await android.areNotificationsEnabled() ?? false;
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) return (await ios.checkPermissions())?.isEnabled ?? false;
    final mac = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (mac != null) return (await mac.checkPermissions())?.isEnabled ?? false;
    return false;
  }

  @override
  Future<bool> exactAlarmsAllowed() async {
    if (!_platformSupported) return true;
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return android == null
        ? true
        : (await android.canScheduleExactNotifications() ?? false);
  }

  @override
  Future<void> openExactAlarmSettings() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestExactAlarmsPermission();
  }

  @override
  Future<bool> requestPermissionIfNeeded() async {
    await init();
    if (!_platformSupported) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final ok = await android.requestNotificationsPermission() ?? false;
      await android.requestExactAlarmsPermission();
      return ok;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return true;
  }

  NotificationDetails _details(AlertStyle style) {
    switch (style) {
      case AlertStyle.fiveTick:
        // Android: five short vibrations and no sound. (Channel settings cannot
        // be changed once created, so this is a new channel id.)
        return NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_vibrate5',
            'Prayer alerts (five vibrations)',
            channelDescription:
                'Prayer time alerts that vibrate five times, silently',
            importance: Importance.high,
            priority: Priority.high,
            playSound: false,
            enableVibration: true,
            vibrationPattern: fiveVibrationPattern,
          ),
          iOS: DarwinNotificationDetails(sound: '$_fiveTickSound.wav'),
          macOS: DarwinNotificationDetails(sound: '$_fiveTickSound.wav'),
        );
      case AlertStyle.silent:
        return const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_silent',
            'Prayer alerts (silent)',
            importance: Importance.low,
            priority: Priority.low,
            playSound: false,
            enableVibration: false,
          ),
          iOS: DarwinNotificationDetails(presentSound: false),
          macOS: DarwinNotificationDetails(presentSound: false),
        );
      case AlertStyle.azan:
        // Azan recording from tool/install_azan.sh (source in the registry).
        // iOS and macOS use a 29 second cut because of the OS 30 second limit.
        return const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_azan',
            'Prayer alerts (Azan)',
            channelDescription: 'Prayer time alerts with the Azan',
            importance: Importance.high,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound(_azanSound),
          ),
          iOS: DarwinNotificationDetails(sound: '$_azanSound.wav'),
          macOS: DarwinNotificationDetails(sound: '$_azanSound.wav'),
        );
      case AlertStyle.azan2:
        return const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_azan2',
            'Prayer alerts (Azan 2)',
            channelDescription: 'Prayer time alerts with the second Azan',
            importance: Importance.high,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound(_azan2Sound),
          ),
          iOS: DarwinNotificationDetails(sound: '$_azan2Sound.wav'),
          macOS: DarwinNotificationDetails(sound: '$_azan2Sound.wav'),
        );
      case AlertStyle.azanRefaat:
        return const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_azan_refaat',
            'Prayer alerts (Azan, Muhammad Refaat)',
            channelDescription:
                'Prayer time alerts with the Azan of Muhammad Refaat',
            importance: Importance.high,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound(_azanRefaatSound),
          ),
          iOS: DarwinNotificationDetails(sound: '$_azanRefaatSound.wav'),
          macOS: DarwinNotificationDetails(sound: '$_azanRefaatSound.wav'),
        );
      case AlertStyle.standard:
        return const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_standard',
            'Prayer alerts',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
        );
    }
  }

  @override
  Future<SchedulingReport> replaceAll(
    List<PlannedAlert> plan, {
    required String Function(PlannedAlert) title,
    required String Function(PlannedAlert) body,
  }) async {
    if (!_platformSupported) {
      return const SchedulingReport(
        scheduled: 0,
        exact: false,
        supported: false,
        note: 'Scheduled alerts are not supported on this platform.',
      );
    }
    await init();
    await _plugin.cancelAll();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final exact = android == null
        ? true
        : (await android.canScheduleExactNotifications() ?? false);
    var count = 0;
    for (final a in plan) {
      await _plugin.zonedSchedule(
        id: a.id,
        title: title(a),
        body: body(a),
        scheduledDate: tz.TZDateTime.from(a.utc, tz.UTC),
        notificationDetails: _details(a.style),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
      count++;
    }
    return SchedulingReport(
      scheduled: count,
      exact: exact,
      supported: true,
      note: exact
          ? null
          : 'Exact alarms are not allowed; alerts may be delayed by minutes.',
    );
  }
}
