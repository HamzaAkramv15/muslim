import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/app.dart';
import 'package:muslim/features/prayer/methods.dart';
import 'package:muslim/features/settings/settings.dart';
import 'package:muslim/ui/settings_screen.dart';

import 'support/test_services.dart';

void main() {
  testWidgets('English shell shows the five destinations', (tester) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(testServices);
    await tester.pumpWidget(
      MuslimApp(services: s!, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    for (final label in ['Home', 'Quran', 'Learn', 'Prayer', 'Library']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
  });

  testWidgets('Arabic shell is right-to-left with Arabic labels', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(testServices);
    await tester.pumpWidget(
      MuslimApp(services: s!, locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('القرآن'), findsWidgets);
  });

  testWidgets('home asks for a location first and never guesses one', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(testServices);
    await tester.pumpWidget(
      MuslimApp(services: s!, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose your location'), findsOneWidget);
    expect(find.text('Next prayer'), findsNothing);
  });

  testWidgets('with a place but no method, home asks for the method', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(
      () => testServices(settings: const Settings(place: ankaraPlace)),
    );
    await tester.pumpWidget(
      MuslimApp(services: s!, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose a calculation method'), findsOneWidget);
    expect(find.text('Next prayer'), findsNothing);
  });

  testWidgets('with place and method, home shows next prayer and the method', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(
      () => testServices(
        settings: const Settings(place: ankaraPlace, methodId: 'mwl'),
      ),
    );
    await tester.pumpWidget(
      MuslimApp(services: s!, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Next prayer'), findsOneWidget);
    expect(find.textContaining('Muslim World League'), findsWidgets);
    // 09:00 UTC is 12:00 local in Ankara, so the next prayer is Dhuhr or Asr.
    expect(
      find.text('Asr').evaluate().isNotEmpty ||
          find.text('Dhuhr').evaluate().isNotEmpty,
      isTrue,
    );
    expect(methods.any((m) => m.id == 'mwl'), isTrue);
  });

  testWidgets(
    'English menus with Arabic content: nav stays English, prayers and surahs are Arabic',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(
        () => testServices(
          settings: const Settings(
            place: ankaraPlace,
            methodId: 'mwl',
            contentLocaleCode: 'ar',
          ),
        ),
      );
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MuslimApp(services: s!, locale: const Locale('en')),
      );
      await tester.pumpAndSettle();
      final ctx = tester.element(find.byType(Scaffold).first);
      expect(
        Directionality.of(ctx),
        TextDirection.ltr,
        reason: 'menus stay left-to-right',
      );
      expect(find.text('Quran'), findsWidgets); // navigation in English
      expect(find.text('الفجر'), findsWidgets); // prayer names in Arabic
      expect(find.text('Fajr'), findsNothing);
      await tester.tap(find.text('Quran').last);
      await tester.pumpAndSettle();
      expect(find.text('الفاتحة'), findsWidgets);
      expect(find.text('Al-Fatiha'), findsNothing);
    },
  );

  test(
    'content language survives save and load, and null means same as menus',
    () {
      const a = Settings(contentLocaleCode: 'ar');
      expect(Settings.fromJson(a.toJson()).contentLocaleCode, 'ar');
      expect(a.withLocale('en').contentLocaleCode, 'ar');
      expect(a.withContentLocale(null).contentLocaleCode, isNull);
    },
  );

  testWidgets(
    'with page transitions off, a page is there on the very next frame',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(
        () => testServices(settings: const Settings(transitions: false)),
      );
      await tester.pumpWidget(
        MuslimApp(services: s!, locale: const Locale('en')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune).first);
      await tester.pump(); // build the route
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(
        Settings.fromJson(const Settings(transitions: false).toJson())
            .transitions,
        isFalse,
      );
    },
  );

  testWidgets(
    'with page transitions on, the page is still sliding after one frame',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(testServices);
      await tester.pumpWidget(
        MuslimApp(services: s!, locale: const Locale('en')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    },
  );
}
