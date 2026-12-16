import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/notifications/alert_planner.dart';
import 'package:muslim/features/prayer/schedule_service.dart';
import 'package:muslim/features/settings/settings.dart';
import 'package:muslim/ui/location_picker.dart';
import 'package:muslim/ui/qibla_screen.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/l10n/app_localizations.dart';

import '../support/test_services.dart';

class NoGps implements DeviceLocation {
  @override
  Future<Place?> current() async => null;
}

Widget plain(Widget child) => MaterialApp(
  theme: buildTheme(brightness: Brightness.light, languageCode: 'en'),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  testWidgets('denied notifications never show a scheduled message', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final sched = FakeScheduler()
      ..enabled = false
      ..grantsOnRequest = false;
    final s = await tester.runAsync(
      () => testServices(
        scheduler: sched,
        settings: Settings(
          place: ankaraPlace,
          methodId: 'mwl',
          alerts: {
            Prayer.fajr: const AlertSetting(
              enabled: true,
              style: AlertStyle.fiveTick,
            ),
          },
        ),
      ),
    );
    await tester.binding.setSurfaceSize(const Size(500, 3000));
    await tester.pumpWidget(
      MuslimApp(services: s!, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    // There is no Save button: any change saves itself after a short pause.
    await tester.scrollUntilVisible(
      find.text('Fajr'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    final fajrSwitch = find
        .descendant(
          of: find
              .ancestor(of: find.text('Fajr'), matching: find.byType(CreamCard))
              .first,
          matching: find.byType(Switch),
        )
        .first;
    await tester.tap(fajrSwitch);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(fajrSwitch);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    // The result note sits at the bottom of the list.
    await tester.scrollUntilVisible(
      find.text('Sources and licences'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    expect(find.textContaining('alerts scheduled'), findsNothing);
    expect(sched.calls, 0);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('searching a city and tapping it saves the place', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(testServices);
    await tester.pumpWidget(
      plain(
        Builder(
          builder: (c) => TextButton(
            onPressed: () => pickLocation(c, s!, device: NoGps()),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'istanbul');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Europe/Istanbul').first);
    await tester.pumpAndSettle();
    expect(s!.settings.value.place?.timeZone, 'Europe/Istanbul');
  });

  testWidgets(
    'first place offers five-tick alerts and says how to change them',
    (tester) async {
      unmountOnTearDown(tester);
      SharedPreferences.setMockInitialValues({});
      final s = await tester.runAsync(testServices);
      await tester.pumpWidget(
        plain(
          Scaffold(
            body: Builder(
              builder: (c) => TextButton(
                onPressed: () => pickLocation(c, s!, device: NoGps()),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'istanbul');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Europe/Istanbul').first);
      await tester.pumpAndSettle();
      expect(find.text('Prayer alerts'), findsOneWidget);
      expect(find.textContaining('five short vibrations'), findsOneWidget);
      expect(
        find.textContaining('Settings, then Prayer alerts'),
        findsOneWidget,
      );
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      final a = s!.settings.value.alerts;
      expect(a.length, 5);
      expect(
        a.values.every((x) => x.enabled && x.style == AlertStyle.fiveTick),
        isTrue,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('five vibrations'), findsOneWidget);
    },
  );

  testWidgets('denied GPS shows a message and does not set a place', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(testServices);
    await tester.pumpWidget(
      plain(LocationPickerScreen(services: s!, device: NoGps())),
    );
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Location permission was not granted'),
      findsOneWidget,
    );
    expect(s.settings.value.place, isNull);
  });

  testWidgets('saving alert settings plans a capped, ordered schedule', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final sched = FakeScheduler();
    final s = await tester.runAsync(
      () => testServices(
        scheduler: sched,
        settings: Settings(
          place: ankaraPlace,
          methodId: 'mwl',
          alerts: {
            for (final p in [
              Prayer.fajr,
              Prayer.dhuhr,
              Prayer.asr,
              Prayer.maghrib,
              Prayer.isha,
            ])
              p: const AlertSetting(enabled: true, style: AlertStyle.fiveTick),
          },
        ),
      ),
    );
    await tester.binding.setSurfaceSize(const Size(500, 3000));
    await tester.pumpWidget(
      MuslimApp(services: s!, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    // There is no Save button: any change saves itself after a short pause.
    await tester.scrollUntilVisible(
      find.text('Fajr'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    final fajrSwitch = find
        .descendant(
          of: find
              .ancestor(of: find.text('Fajr'), matching: find.byType(CreamCard))
              .first,
          matching: find.byType(Switch),
        )
        .first;
    await tester.tap(fajrSwitch);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(fajrSwitch);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    // The result note sits at the bottom of the list.
    await tester.scrollUntilVisible(
      find.text('Sources and licences'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(sched.last.length, 200);
    expect(find.textContaining('200 alerts scheduled until'), findsOneWidget);
    expect(find.textContaining('Alerts depend on the phone'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('Qibla screen shows the London bearing and a no-compass notice', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    await tester.pumpWidget(
      plain(
        QiblaScreen(
          compass: NoCompass(),
          place: const Place(
            name: 'London',
            latitude: 51.5074,
            longitude: -0.1278,
            timeZone: 'Europe/London',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('119.0°'), findsOneWidget);
    expect(find.textContaining('km to the Kaaba'), findsOneWidget);
    expect(find.textContaining('No compass on this device'), findsOneWidget);
  });
}
