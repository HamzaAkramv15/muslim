# Google Play notes

## Exact alarms (prayer alerts)

Prayer alerts must fire at the exact minute, so the Android manifest declares:

- `SCHEDULE_EXACT_ALARM` with `maxSdkVersion="32"` (Android 12 and 12L: the user can revoke it in system settings).
- `USE_EXACT_ALARM` (Android 13+: granted at install and cannot be revoked).

Play restricts `USE_EXACT_ALARM` to apps whose **core function** is alarms,
timers or calendar reminders, and asks for a declaration in Play Console
(App content, "Exact alarm permission"). Prayer-time reminders are a
time-critical, user-visible reminder function, but approval is Google's
decision, so before the first release:

1. Fill in the declaration: "Prayer time reminders that must sound at the exact
   calculated time (Fajr, Dhuhr, Asr, Maghrib, Isha); a late alert defeats the
   purpose."
2. If Play refuses it, delete the `USE_EXACT_ALARM` line from
   `android/app/src/main/AndroidManifest.xml` and raise the `maxSdkVersion` limit
   on `SCHEDULE_EXACT_ALARM` (remove the attribute). The app already shows a
   banner in Settings, Prayer alerts, with a button to the system screen when
   exact alarms are off (`AlertScheduler.exactAlarmsAllowed`), so it keeps
   working with the user's consent.
3. Re-test on a device with `adb shell dumpsys alarm | grep com.example.muslim`:
   alarms must show `window=0` (exact), not a one-hour window.

## Background refresh

`workmanager` re-plans alerts every 12 hours on Android
(`lib/features/notifications/background_refresh.dart`). No foreground service,
no special permission.

## Other

- Notification permission (`POST_NOTIFICATIONS`) is requested only after the user
  agrees to alerts on first location choice or in Settings.
- Application id is still `com.example.muslim`; change it before release.
