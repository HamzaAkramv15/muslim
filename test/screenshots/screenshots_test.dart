// Renders the real screens to PNG files in docs/screenshots/new using the
// real bundled data and the app's own fonts. Run: flutter test test/screenshots
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/app.dart';
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/settings/settings.dart';

import '../support/test_services.dart';

const out = 'docs/screenshots/new';

Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$out/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Widget framed(GlobalKey key, Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: RepaintBoundary(
      key: key,
      child: SizedBox(width: 390, height: 844, child: child),
    ),
  ),
);

const london = Place(
  name: 'London',
  latitude: 51.5074,
  longitude: -0.1278,
  timeZone: 'Europe/London',
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  Future<void> scene(
    WidgetTester tester,
    String name,
    Settings settings, {
    String locale = 'en',
    int tab = 0,
    ThemeMode mode = ThemeMode.light,
    bool bookmarks = false,
    Future<void> Function(WidgetTester)? after,
  }) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices(settings: settings);
      await preloadTranslations(x);
      if (bookmarks) {
        for (final (surah, ayah) in [(2, 255), (112, 1), (94, 5)]) {
          await x.db
              .into(x.db.bookmarks)
              .insert(
                BookmarksCompanion.insert(
                  itemId: 'quran:$surah:$ayah',
                  createdAt: DateTime.utc(2026, 12, 13),
                ),
              );
        }
      }
      return x;
    });
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(430, 900));
    await tester.pumpWidget(
      framed(
        key,
        MuslimApp(
          services: s!,
          locale: Locale(locale),
          initialTab: tab,
          themeMode: mode,
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (after != null) await after(tester);
    await shot(tester, key, name);
  }

  const base = Settings(
    place: ankaraPlace,
    methodId: 'mwl',
    translationIds: ['en.sahih'],
    lastReadSurah: 2,
    lastReadAyah: 142,
  );

  Future<void> openReader(WidgetTester t, String surah) async {
    await t.scrollUntilVisible(
      find.text(surah),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle(); // let the scroll fling finish before tapping
    await t.tap(find.text(surah));
    await t.pumpAndSettle();
  }

  testWidgets('01 home first run', (t) async {
    await scene(t, '01-home-first-run', const Settings());
  });
  testWidgets('02 home', (t) async {
    await scene(t, '02-home', base);
  });
  testWidgets('03 home arabic', (t) async {
    await scene(t, '03-home-arabic-rtl', base, locale: 'ar');
  });
  testWidgets('04 home dark', (t) async {
    await scene(t, '04-home-dark', base, mode: ThemeMode.dark);
  });
  testWidgets('05 quran surahs', (t) async {
    await scene(t, '05-quran-surahs', base, tab: 1);
  });
  testWidgets('06 quran juz', (t) async {
    await scene(
      t,
      '06-quran-juz',
      base,
      tab: 1,
      after: (t) async {
        await t.tap(find.text('Juz'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('07 reader', (t) async {
    await scene(
      t,
      '07-reader-ikhlas',
      base,
      tab: 1,
      after: (t) => openReader(t, 'Al-Ikhlaas'),
    );
  });
  testWidgets('08 reader arabic dark', (t) async {
    await scene(
      t,
      '08-reader-fatiha-arabic-dark',
      base,
      locale: 'ar',
      tab: 1,
      mode: ThemeMode.dark,
      after: (t) async {
        await t.tap(find.text('Al-Faatiha'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('09 verse actions', (t) async {
    await scene(
      t,
      '09-reader-verse-actions',
      base,
      tab: 1,
      after: (t) async {
        await openReader(t, 'Al-Ikhlaas');
        await t.tapAt(const Offset(200, 640));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('10 prayer', (t) async {
    await scene(t, '10-prayer', base, tab: 2);
  });
  testWidgets('11 library', (t) async {
    await scene(t, '11-library', base, tab: 4, bookmarks: true);
  });
  testWidgets('12 learn', (t) async {
    await scene(t, '12-worship', base, tab: 3);
  });
  testWidgets('13 settings', (t) async {
    await scene(
      t,
      '13-settings',
      base,
      after: (t) async {
        await t.tap(find.byIcon(Icons.tune));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('14 search', (t) async {
    await scene(
      t,
      '14-search',
      base,
      after: (t) async {
        await t.tap(find.byIcon(Icons.search).first);
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), 'patience');
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('15 qibla', (t) async {
    await scene(
      t,
      '15-qibla-london',
      const Settings(
        place: london,
        methodId: 'mwl',
        translationIds: ['en.sahih'],
      ),
      tab: 2,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Qibla'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.tap(find.text('Qibla'));
        await t.pumpAndSettle();
      },
    );
  });
}
