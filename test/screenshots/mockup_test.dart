// Renders the real screens (mockup-direction design) to PNG files in docs/screenshots/mockup-design using the
// real bundled data and the app's own fonts. Run: flutter test test/screenshots
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muslim/app.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:muslim/features/calendar/season.dart';
import 'package:muslim/features/prayer/prayer_guide.dart';
import 'package:muslim/features/tafsir/tafsir_store.dart';
import 'package:muslim/ui/study_sheet.dart';
import 'package:muslim/ui/jumuah_screen.dart';
import 'package:muslim/ui/names_screen.dart';
import 'package:muslim/ui/zakat_screen.dart';
import 'package:muslim/ui/prophets_screen.dart';
import 'package:muslim/ui/path_screen.dart';
import 'package:muslim/ui/stories_hub_screen.dart';
import 'package:muslim/ui/stories_screen.dart';
import 'package:muslim/ui/sahaba_screen.dart';
import 'package:muslim/ui/wudu_steps_screen.dart';
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/location/place.dart';
import 'package:muslim/features/notes/notes_repo.dart';
import 'package:muslim/features/settings/settings.dart';

import '../support/test_services.dart';

const out = 'docs/screenshots/mockup-design';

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
    bool notes = false,
    bool prayerLog = false,
    DateTime? at,
    bool settle = true,
    Season? season,
    Future<void> Function(WidgetTester)? after,
  }) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices(settings: settings, now: at);
      await preloadTranslations(x);
      if (notes) {
        await NotesRepo(x.db).add(
          'quran:2:255',
          'Re-read with the tafsir tonight.',
          DateTime.utc(2026, 12, 20),
        );
      }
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
      if (prayerLog) {
        const names = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
        for (var d = 1; d <= 13; d++) {
          final n = d % 6 == 0 ? 0 : (d % 4 == 0 ? 3 : (d % 7 == 0 ? 2 : 5));
          for (var i = 0; i < n; i++) {
            await x.db
                .into(x.db.prayerLog)
                .insert(
                  PrayerLogData(
                    day: '2026-12-${d.toString().padLeft(2, '0')}',
                    prayer: names[i],
                    state: 'done',
                  ),
                );
          }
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
          seasonOverride: season,
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Scene images decode asynchronously; load them for real before shooting.
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(Scaffold).first);
      for (final f in Directory('assets/images/scenes').listSync()) {
        await precacheImage(AssetImage(f.path), ctx);
      }
    });
    await tester.pumpAndSettle();
    if (after != null) await after(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 500));
    }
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
    await scene(t, '10-prayer', base, tab: 3);
  });
  testWidgets('11 library', (t) async {
    await scene(t, '11-library', base, tab: 4, bookmarks: true);
  });
  testWidgets('12 learn', (t) async {
    await scene(t, '12-learn', base, tab: 2);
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
      tab: 3,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Qibla'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.drag(find.byType(Scrollable).first, const Offset(0, -260));
        await t.pumpAndSettle();
        await t.tap(find.text('Qibla'));
        await t.pumpAndSettle();
      },
    );
  });

  testWidgets('16 story study', (t) async {
    await scene(
      t,
      '16-story-surah-yusuf',
      base,
      tab: 2,
      after: (t) async {
        await t.tap(find.text('Surah Yusuf'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('17 qibla dark', (t) async {
    await scene(
      t,
      '17-qibla-dark',
      const Settings(
        place: london,
        methodId: 'mwl',
        translationIds: ['en.sahih'],
      ),
      tab: 3,
      mode: ThemeMode.dark,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Qibla'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.drag(find.byType(Scrollable).first, const Offset(0, -260));
        await t.pumpAndSettle();
        await t.tap(find.text('Qibla'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('18 learn dark', (t) async {
    await scene(t, '18-learn-dark', base, tab: 2, mode: ThemeMode.dark);
  });
  testWidgets('19 prayer dark', (t) async {
    await scene(t, '19-prayer-dark', base, tab: 3, mode: ThemeMode.dark);
  });
  testWidgets('20 quran arabic', (t) async {
    await scene(t, '20-quran-arabic-rtl', base, locale: 'ar', tab: 1);
  });

  testWidgets('21 reader dark', (t) async {
    await scene(
      t,
      '21-reader-ikhlas-dark',
      base,
      tab: 1,
      mode: ThemeMode.dark,
      after: (t) => openReader(t, 'Al-Ikhlaas'),
    );
  });

  testWidgets('22 tasbih', (t) async {
    await scene(
      t,
      '23-tasbih',
      base,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Tasbih counter'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Tasbih counter'));
        await t.pumpAndSettle();
        for (var i = 0; i < 21; i++) {
          await t.tapAt(const Offset(215, 330));
          await t.pump(const Duration(milliseconds: 20));
        }
        await t.pumpAndSettle();
      },
    );
  });

  testWidgets('24 wide window', (t) async {
    unmountOnTearDown(t);
    final s = await t.runAsync(() async {
      final x = await testServices(settings: base);
      await preloadTranslations(x);
      return x;
    });
    final key = GlobalKey();
    await t.binding.setSurfaceSize(const Size(1280, 800));
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: 1280,
            height: 800,
            child: MuslimApp(
              services: s!,
              locale: const Locale('en'),
              themeMode: ThemeMode.light,
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.runAsync(() async {
      final ctx = t.element(find.byType(Scaffold).first);
      for (final f in Directory('assets/images/scenes').listSync()) {
        await precacheImage(AssetImage(f.path), ctx);
      }
    });
    await t.pumpAndSettle();
    await shot(t, key, '24-wide-window-desktop');
  });

  testWidgets('25 prayer marks', (t) async {
    await scene(
      t,
      '25-prayer-marked',
      base,
      tab: 3,
      after: (t) async {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -320));
        await t.pumpAndSettle();
        final marks = find.byType(InkResponse);
        await t.tap(marks.at(0));
        await t.pump(const Duration(milliseconds: 100));
        await t.tap(marks.at(1));
        await t.pumpAndSettle();
        expect(find.textContaining('2 of 5 marked'), findsOneWidget);
      },
    );
  });

  testWidgets('55 prayer history', (t) async {
    await scene(
      t,
      '55-prayer-history',
      base,
      tab: 3,
      prayerLog: true,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Prayer history'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Prayer history'));
        await t.pumpAndSettle();
        expect(find.text('December 2026'), findsOneWidget);
      },
    );
  });

  for (final (name, loc, mode, row, at) in [
    ('62-hijri-calendar', 'en', ThemeMode.light, 'Hijri calendar', null),
    (
      '63-hijri-calendar-ramadan-ar-dark',
      'ar',
      ThemeMode.dark,
      'التقويم الهجري',
      DateTime.utc(2027, 2, 14, 9, 0),
    ),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 3,
        locale: loc,
        mode: mode,
        at: at,
        after: (t) async {
          // Real-time read first: the asset bundle keeps the first read.
          await t.runAsync(() async {
            await rootBundle.loadString('assets/data/fasting_days.json');
            await rootBundle.loadString('assets/data/fasting_days.sha256');
          });
          await t.scrollUntilVisible(
            find.text(row),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await t.tap(find.text(row));
          await t.pumpAndSettle();
        },
      );
    });
  }

  Future<void> preloadAdhkar(WidgetTester t) => t.runAsync(() async {
    await rootBundle.loadString('assets/data/adhkar.json');
    await rootBundle.loadString('assets/data/adhkar.sha256');
  });

  for (final (name, loc, mode, row, cat) in [
    ('64-adhkar', 'en', ThemeMode.light, 'Adhkar and duas', null),
    (
      '65-adhkar-sleep-ar-dark',
      'ar',
      ThemeMode.dark,
      'الأذكار والأدعية',
      'النوم والاستيقاظ',
    ),
    (
      '66-adhkar-morning',
      'en',
      ThemeMode.light,
      'Adhkar and duas',
      'Morning and evening',
    ),
    (
      '76-adhkar-home-ar-count',
      'ar',
      ThemeMode.light,
      'الأذكار والأدعية',
      'البيت والسفر',
    ),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 3,
        locale: loc,
        mode: mode,
        after: (t) async {
          await preloadAdhkar(t);
          await t.scrollUntilVisible(
            find.text(row),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await t.tap(find.text(row));
          await t.pump(const Duration(seconds: 1));
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)),
          );
          await t.pump(const Duration(seconds: 1));
          if (cat != null) {
            await t.tap(find.text(cat));
            await t.pump(const Duration(seconds: 1));
            await t.pump(const Duration(seconds: 1));
          }
        },
      );
    });
  }

  testWidgets('67 home dhikr of the day on a Friday', (t) async {
    await scene(
      t,
      '67-home-dhikr-friday',
      base,
      tab: 0,
      mode: ThemeMode.dark,
      at: DateTime.utc(2026, 12, 18, 9, 0),
      after: (t) async {
        await preloadAdhkar(t);
        await t.pumpAndSettle(const Duration(seconds: 1));
        await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await t.pumpAndSettle();
      },
    );
  });

  for (final (name, loc, mode, row) in [
    ('68-worship-guides', 'en', ThemeMode.light, 'Wudu and voluntary prayers'),
    (
      '69-worship-guides-ar-dark',
      'ar',
      ThemeMode.dark,
      'الوضوء والصلوات النافلة',
    ),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 3,
        locale: loc,
        mode: mode,
        after: (t) async {
          await t.runAsync(() async {
            await rootBundle.loadString('assets/data/worship_guides.json');
            await rootBundle.loadString('assets/data/worship_guides.sha256');
          });
          await t.scrollUntilVisible(
            find.text(row),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await t.tap(find.text(row));
          await t.pump(const Duration(seconds: 1));
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)),
          );
          await t.pump(const Duration(seconds: 1));
        },
      );
    });
  }

  for (final (name, loc, mode, row, at) in [
    (
      '70-calendar-arafah-en',
      'en',
      ThemeMode.light,
      'Hijri calendar',
      DateTime.utc(2027, 5, 15, 9),
    ),
    (
      '71-calendar-ashura-ar-dark',
      'ar',
      ThemeMode.dark,
      'التقويم الهجري',
      DateTime.utc(2027, 6, 15, 9),
    ),
    (
      '72-calendar-qadr-en-dark',
      'en',
      ThemeMode.dark,
      'Hijri calendar',
      DateTime.utc(2027, 3, 6, 9),
    ),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 3,
        locale: loc,
        mode: mode,
        at: at,
        after: (t) async {
          await t.scrollUntilVisible(
            find.text(row),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await t.tap(find.text(row));
          await t.pump(const Duration(seconds: 1));
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)),
          );
          await t.pump(const Duration(seconds: 1));
          if (name.contains('ashura')) {
            await t.drag(find.byType(Scrollable).first, const Offset(0, -420));
            await t.pump(const Duration(seconds: 1));
          }
        },
      );
    });
  }

  testWidgets('74 dhikr of the day opens the dhikr itself', (t) async {
    await scene(
      t,
      '74-dhikr-opens-in-place',
      base,
      mode: ThemeMode.dark,
      after: (t) async {
        await t.runAsync(() async {
          await rootBundle.loadString('assets/data/adhkar.json');
        });
        await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await t.pump(const Duration(seconds: 1));
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
        await t.tap(find.text('Dhikr of the day'));
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
      },
    );
  });

  for (final (name, loc, mode) in [
    ('56-ramadan-card', 'en', ThemeMode.light),
    ('57-ramadan-card-ar-dark', 'ar', ThemeMode.dark),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 3,
        locale: loc,
        mode: mode,
        at: DateTime.utc(2027, 2, 14, 9, 0),
        after: (t) async {
          await t.drag(find.byType(Scrollable).first, const Offset(0, -430));
          await t.pumpAndSettle();
          await t.tap(find.byType(Switch));
          await t.pumpAndSettle();
        },
      );
    });
  }

  for (final (name, loc, mode) in [
    ('58-fasting-days', 'en', ThemeMode.light),
    ('59-fasting-days-ar-dark', 'ar', ThemeMode.dark),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 3,
        locale: loc,
        mode: mode,
        after: (t) async {
          // Read the data file in real time first (the asset bundle keeps the
          // first read, which must not be made inside the fake test clock).
          await t.runAsync(() async {
            await rootBundle.loadString('assets/data/fasting_days.json');
            await rootBundle.loadString('assets/data/fasting_days.sha256');
          });
          final title = loc == 'ar' ? 'أيام الصيام' : 'Fasting days';
          await t.scrollUntilVisible(
            find.text(title),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await t.tap(find.text(title));
          await t.pump(const Duration(milliseconds: 100));
          // The page reads its data file; give that real time to finish.
          for (var i = 0; i < 40; i++) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)),
            );
            await t.pump(const Duration(milliseconds: 50));
            if (find.byType(CircularProgressIndicator).evaluate().isEmpty)
              break;
          }
          expect(find.byType(CircularProgressIndicator), findsNothing);
          await t.pumpAndSettle();
        },
      );
    });
  }

  testWidgets('26 khatm setup and plan', (t) async {
    await scene(
      t,
      '26-khatm-setup',
      base,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Quran khatma plan'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Quran khatma plan'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('27 khatm in progress', (t) async {
    await scene(
      t,
      '27-khatm-plan',
      base,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Quran khatma plan'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Quran khatma plan'));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text('Start plan'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.drag(find.byType(Scrollable).first, const Offset(0, -150));
        await t.pumpAndSettle();
        await t.tap(find.text('Start plan'));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text('Mark as read'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.tap(find.text('Mark as read'));
        await t.pumpAndSettle();
        expect(find.text('Read'), findsOneWidget);
      },
    );
  });

  Future<void> openPlan(WidgetTester t) async {
    await t.scrollUntilVisible(
      find.text('Quran khatma plan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Quran khatma plan'));
    await t.pumpAndSettle();
  }

  testWidgets('60 khatm by daily time, spread over prayers', (t) async {
    await scene(
      t,
      '60-khatm-by-time',
      base,
      after: (t) async {
        await openPlan(t);
        await t.tap(find.text('By daily time'));
        await t.pumpAndSettle();
        await t.tap(find.text('After each prayer (app times)'));
        await t.pumpAndSettle();
        await t.tap(find.byIcon(Icons.add).first);
        await t.pumpAndSettle();
      },
    );
  });

  testWidgets('61 khatm plan with prayer sittings', (t) async {
    await scene(
      t,
      '61-khatm-sittings',
      base,
      after: (t) async {
        await openPlan(t);
        await t.tap(find.text('After each prayer (app times)'));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text('Start plan'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.drag(find.byType(Scrollable).first, const Offset(0, -150));
        await t.pumpAndSettle();
        await t.tap(find.text('Start plan'));
        await t.pumpAndSettle();
        await t.drag(find.byType(Scrollable).first, const Offset(0, 900));
        await t.pumpAndSettle();
        expect(find.text("Today's sittings"), findsOneWidget);
      },
    );
  });

  testWidgets('28 reciter picker', (t) async {
    await scene(
      t,
      '28-reciter-picker',
      base,
      after: (t) async {
        await t.tap(find.byIcon(Icons.tune));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text('Reciter'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Mishary Alafasy').first);
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('29 reciter search minshawi', (t) async {
    await scene(
      t,
      '29-reciter-search-minshawi',
      base,
      after: (t) async {
        await t.tap(find.byIcon(Icons.tune));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text('Reciter'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Mishary Alafasy').first);
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), 'minshawi');
        await t.pumpAndSettle();
        expect(find.textContaining('Minshawi'), findsWidgets);
      },
    );
  });

  testWidgets('30 tasbih arabic dark', (t) async {
    await scene(
      t,
      '30-tasbih-arabic-dark',
      base,
      locale: 'ar',
      mode: ThemeMode.dark,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('عدّاد التسبيح'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('عدّاد التسبيح'));
        await t.pumpAndSettle();
        for (var i = 0; i < 12; i++) {
          await t.tapAt(const Offset(215, 330));
          await t.pump(const Duration(milliseconds: 20));
        }
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('31 khatm arabic dark', (t) async {
    await scene(
      t,
      '31-khatm-arabic-dark',
      base,
      locale: 'ar',
      mode: ThemeMode.dark,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('خطة ختمة القرآن'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('خطة ختمة القرآن'));
        await t.pumpAndSettle();
        await t.tap(find.text('ابدأ الخطة'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('32 reciter search arabic dark', (t) async {
    await scene(
      t,
      '32-reciter-search-arabic-dark',
      base,
      locale: 'ar',
      mode: ThemeMode.dark,
      after: (t) async {
        await t.tap(find.byIcon(Icons.tune));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text('مشاري راشد العفاسي'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('مشاري راشد العفاسي').first);
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), 'منشاوي');
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('33 prayer marks dark', (t) async {
    await scene(
      t,
      '33-prayer-marked-dark',
      base,
      tab: 3,
      mode: ThemeMode.dark,
      after: (t) async {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -320));
        await t.pumpAndSettle();
        final marks = find.byType(InkResponse);
        await t.tap(marks.at(0));
        await t.pump(const Duration(milliseconds: 100));
        await t.tap(marks.at(2));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('34 library arabic dark', (t) async {
    await scene(
      t,
      '34-library-arabic-dark',
      base,
      tab: 4,
      locale: 'ar',
      mode: ThemeMode.dark,
      bookmarks: true,
    );
  });

  testWidgets('35 hadith library', (t) async {
    await scene(
      t,
      '35-hadith-library',
      base,
      tab: 2,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Hadith'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Hadith'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('36 hadith detail', (t) async {
    await scene(
      t,
      '36-hadith-detail-nawawi',
      base,
      tab: 2,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Hadith'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Hadith'));
        await t.pumpAndSettle();
        await t.tap(find.text('Forty Hadith of an-Nawawi'));
        await t.pumpAndSettle();
        await t.tap(find.text('#1'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('37 hadith detail arabic dark', (t) async {
    await scene(
      t,
      '37-hadith-detail-arabic-dark',
      base,
      tab: 2,
      locale: 'ar',
      mode: ThemeMode.dark,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('الحديث'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('الحديث').last);
        await t.pumpAndSettle();
        await t.tap(find.text('الأربعون النووية'));
        await t.pumpAndSettle();
        await t.tap(find.text('#1'));
        await t.pumpAndSettle();
      },
    );
  });

  Future<void> studyScene(
    WidgetTester t,
    String name, {
    String locale = 'en',
    ThemeMode mode = ThemeMode.light,
    bool translationsTab = false,
  }) async {
    tafsirClientFactory = () => MockClient((req) async {
      final f = req.url.path.contains('/ar-')
          ? 'test/fixtures/tafsir_ar_muyassar_2_255.json'
          : 'test/fixtures/tafsir_en_jalalayn_2_255.json';
      return http.Response.bytes(
        File(f).readAsBytesSync(),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    await scene(
      t,
      name,
      base,
      locale: locale,
      mode: mode,
      tab: 1,
      after: (t) async {
        final ctx = t.element(find.byType(Scaffold).first);
        final svc = (t.widget(find.byType(MuslimApp)) as MuslimApp).services;
        final ayah = svc.quran.firstWhere((a) => a.surah == 2 && a.ayah == 255);
        showStudy(ctx, svc, ayah);
        await t.pumpAndSettle();
        if (translationsTab) {
          await t.tap(find.text(locale == 'ar' ? 'الترجمات' : 'Translations'));
          await t.pumpAndSettle();
        }
      },
    );
  }

  testWidgets(
    '38 study explanation',
    (t) async => studyScene(t, '38-study-explanation', locale: 'en'),
  );
  testWidgets(
    '39 study translations',
    (t) async => studyScene(t, '39-study-translations', translationsTab: true),
  );
  testWidgets(
    '40 study explanation arabic dark',
    (t) async => studyScene(
      t,
      '40-study-explanation-arabic-dark',
      locale: 'ar',
      mode: ThemeMode.dark,
    ),
  );

  testWidgets('41 alert settings', (t) async {
    await scene(
      t,
      '41-alert-settings',
      base,
      after: (t) async {
        await t.tap(find.byIcon(Icons.tune));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text('Fajr'),
          500,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.byType(Switch).first);
        await t.pumpAndSettle();
        await t.drag(find.byType(Scrollable).first, const Offset(0, -200));
        await t.pumpAndSettle();
      },
    );
  });

  for (final (name, season, locale, mode) in [
    ('42-season-ramadan-light-en', Season.ramadan, 'en', ThemeMode.light),
    ('43-season-ramadan-dark-ar', Season.ramadan, 'ar', ThemeMode.dark),
    ('44-season-eid-light-en', Season.eidFitr, 'en', ThemeMode.light),
    ('45-season-eid-dark-ar', Season.eidAdha, 'ar', ThemeMode.dark),
    ('46-season-hajj-light-en', Season.hajj, 'en', ThemeMode.light),
    ('47-season-hajj-dark-ar', Season.hajj, 'ar', ThemeMode.dark),
    ('48-season-none-normal-day', Season.none, 'en', ThemeMode.light),
  ]) {
    testWidgets(name, (t) async {
      await scene(t, name, base, season: season, locale: locale, mode: mode);
    });
  }

  for (final (name, loc, mode, row) in [
    ('49-prayer-guide-fajr-en', 'en', ThemeMode.light, 'Fajr'),
    ('50-prayer-guide-isha-ar-dark', 'ar', ThemeMode.dark, 'العشاء'),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 3,
        locale: loc,
        mode: mode,
        after: (t) async {
          await t.runAsync(() => loadPrayerGuides(rootBundle));
          await t.drag(find.byType(Scrollable).first, const Offset(0, -320));
          await t.pumpAndSettle();
          await t.tap(find.text(row).last);
          // Step through the page transition instead of waiting for "settled".
          for (var i = 0; i < 6; i++) {
            await t.pump(const Duration(milliseconds: 250));
          }
        },
      );
    });
  }

  testWidgets('51 full quran', (t) async {
    await scene(
      t,
      '51-full-quran-continuous',
      base,
      tab: 1,
      after: (t) async {
        await t.tap(find.text('Full Quran'));
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 250));
        }
        await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await t.pump(const Duration(milliseconds: 400));
      },
    );
  });

  Future<void> toTopics(WidgetTester t) async {
    await t.scrollUntilVisible(
      find.text('Hadith'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Hadith'));
    await t.pumpAndSettle();
    await t.tap(find.text('Find by topic or feeling'));
    await t.pumpAndSettle();
  }

  testWidgets('80 hifz plan', (t) async {
    await scene(
      t,
      '80-hifz-plan',
      base,
      tab: 1,
      after: (t) async {
        await t.tap(find.text('Memorisation plan'));
        await t.pumpAndSettle();
        await t.tap(find.text('Start the plan'));
        await t.pumpAndSettle();
        await t.tap(find.text('Mark as learned'));
        await t.pumpAndSettle();
        expect(find.textContaining('1 of'), findsOneWidget);
      },
    );
  });
  testWidgets('81 library notes', (t) async {
    await scene(
      t,
      '81-library-notes',
      base,
      tab: 4,
      bookmarks: true,
      notes: true,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Re-read with the tafsir tonight.'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('82 search finds adhkar', (t) async {
    await scene(
      t,
      '82-search-adhkar',
      base,
      tab: 4,
      after: (t) async {
        await t.tap(find.byIcon(Icons.search).first);
        await t.pumpAndSettle();
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await t.pump();
        await t.enterText(find.byType(TextField), 'travel');
        await t.pumpAndSettle();
        expect(find.text('Adhkar and duas'), findsOneWidget);
      },
    );
  });
  Future<void> openWudu(WidgetTester t, int step) async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute(builder: (_) => WuduStepsScreen(initialStep: step)),
    );
    for (var i = 0; i < 40; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 50));
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
    }
    // Let the picture decode (real time), then a few frames.
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('83 wudu steps', (t) async {
    await scene(
      t,
      '83-wudu-step-1',
      base,
      tab: 3,
      after: (t) async {
        await openWudu(t, 0);
        expect(find.text('Washing the hands'), findsOneWidget);
      },
    );
  });
  testWidgets('84 wudu ears step dark', (t) async {
    await scene(
      t,
      '84-wudu-step-7-dark',
      base,
      tab: 3,
      mode: ThemeMode.dark,
      after: (t) async {
        await openWudu(t, 6);
        expect(find.text('Wiping the ears'), findsOneWidget);
      },
    );
  });
  testWidgets('85 wudu arabic', (t) async {
    await scene(
      t,
      '85-wudu-step-4-ar',
      base,
      tab: 3,
      locale: 'ar',
      after: (t) async {
        await openWudu(t, 3);
        expect(find.text('غسل الوجه'), findsOneWidget);
        await t.scrollUntilVisible(
          find.text('الآية'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle(const Duration(milliseconds: 100));
      },
    );
  });
  testWidgets('86 wudu face step names the verse', (t) async {
    await scene(
      t,
      '86-wudu-step-4-verse',
      base,
      tab: 3,
      after: (t) async {
        await openWudu(t, 3);
        expect(find.text('Commanded in the Quran, 5:6'), findsOneWidget);
      },
    );
  });
  final friday = DateTime.utc(2026, 12, 18, 9);
  Future<void> openJumuah(WidgetTester t, {bool scroll = false}) async {
    final svc = (t.widget(find.byType(MuslimApp)) as MuslimApp).services;
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute(
        builder: (_) =>
            JumuahScreen(services: svc, today: DateTime(2026, 12, 18)),
      ),
    );
    for (var i = 0; i < 40; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 50));
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
    }
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('87 home on Friday', (t) async {
    await scene(t, '87-jumuah-home', base, tab: 0, at: friday);
  });
  testWidgets('88 prayer tab on Friday', (t) async {
    await scene(t, '88-jumuah-prayer-tab', base, tab: 3, at: friday);
  });
  testWidgets('89 jumuah screen', (t) async {
    await scene(
      t,
      '89-jumuah-screen',
      base,
      tab: 0,
      at: friday,
      after: (t) => openJumuah(t),
    );
  });
  testWidgets('90 jumuah screen arabic dark', (t) async {
    await scene(
      t,
      '90-jumuah-screen-ar-dark',
      base,
      tab: 0,
      at: friday,
      locale: 'ar',
      mode: ThemeMode.dark,
      after: (t) => openJumuah(t),
    );
  });
  testWidgets('91 names of Allah', (t) async {
    await scene(
      t,
      '91-names-of-allah',
      base,
      tab: 0,
      after: (t) async {
        final nav = t.state<NavigatorState>(find.byType(Navigator).first);
        nav.push(MaterialPageRoute(builder: (_) => const NamesScreen()));
        for (var i = 0; i < 40; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await t.pump(const Duration(milliseconds: 50));
          if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
        }
        for (var i = 0; i < 5; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      },
    );
  });
  Future<void> showKey(WidgetTester t, String key) async {
    await t.scrollUntilVisible(
      find.byKey(Key(key)),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ZakatScreen),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 60,
    );
  }

  Future<void> openZakat(WidgetTester t, {bool result = false}) async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute(builder: (_) => const ZakatScreen()));
    for (var i = 0; i < 20; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.tap(find.text('YER'));
    await t.pump();
    await showKey(t, 'zakat-gram');
    await t.enterText(find.byKey(const Key('zakat-gram')), '2,500');
    await showKey(t, 'zakat-name-0');
    await t.enterText(find.byKey(const Key('zakat-name-0')), 'Cash');
    await t.enterText(find.byKey(const Key('zakat-val-0')), '2,500,000');
    await t.scrollUntilVisible(
      find.byKey(const Key('zakat-preset-gold')),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ZakatScreen),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 60,
    );
    await t.drag(find.byType(ListView).first, const Offset(0, 250));
    await t.pump();
    await t.tap(find.byKey(const Key('zakat-preset-gold')));
    await t.pump();
    await showKey(t, 'zakat-name-1');
    await t.enterText(find.byKey(const Key('zakat-qty-1')), '40');
    await t.enterText(find.byKey(const Key('zakat-val-1')), '60,000');
    await showKey(t, 'zakat-debts');
    await t.enterText(find.byKey(const Key('zakat-debts')), '200,000');
    await showKey(t, 'zakat-year');
    await t.tap(find.byKey(const Key('zakat-year')));
    await t.pump(const Duration(milliseconds: 300));
    if (result) {
      await t.drag(find.byType(ListView).first, const Offset(0, 1500));
    } else {
      await t.drag(find.byType(ListView).first, const Offset(0, 4000));
    }
    await t.pump(const Duration(milliseconds: 300));
  }

  testWidgets('108 zakat result', (t) async {
    await scene(
      t,
      '108-zakat-result',
      base,
      tab: 0,
      after: (t) => openZakat(t, result: true),
    );
  });
  testWidgets('92 zakat calculator', (t) async {
    await scene(t, '92-zakat-calculator', base, tab: 0, after: openZakat);
  });
  testWidgets('93 zakat calculator arabic dark', (t) async {
    await scene(
      t,
      '93-zakat-calculator-ar-dark',
      base,
      tab: 0,
      locale: 'ar',
      mode: ThemeMode.dark,
      after: openZakat,
    );
  });
  Future<void> openProphets(WidgetTester t, {bool detail = false}) async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute(builder: (_) => const ProphetsScreen()));
    for (var i = 0; i < 30; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 50));
      if (find.text('Abraham').evaluate().isNotEmpty) break;
    }
    if (detail) {
      await t.tap(find.textContaining('Abraham').first);
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
  }

  testWidgets('94 prophets list', (t) async {
    await scene(t, '94-prophets', base, tab: 0, after: openProphets);
  });
  testWidgets('95 prophet page', (t) async {
    await scene(
      t,
      '95-prophet-abraham',
      base,
      tab: 0,
      after: (t) => openProphets(t, detail: true),
    );
  });
  Future<void> openStories(
    WidgetTester t, {
    String? chapter,
    double scroll = 0,
    StoryKind kind = StoryKind.prophets,
    String probe = 'Adam',
  }) async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute(builder: (_) => StoriesScreen(kind: kind)));
    for (var i = 0; i < 40; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 50));
      if (find.text(probe).evaluate().isNotEmpty) break;
    }
    if (chapter != null) {
      // the featured card repeats one title, so allow two matches
      final row = find.text(chapter);
      await t.scrollUntilVisible(
        row.evaluate().length > 1 ? row.first : row,
        300,
        scrollable: find
            .descendant(
              of: find.byType(StoriesScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.pump(const Duration(milliseconds: 200));
      await t.tap(find.text(chapter).last);
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      if (scroll != 0) {
        await t.drag(find.byType(ListView).first, Offset(0, -scroll));
        await t.pump(const Duration(milliseconds: 300));
      }
    }
  }

  testWidgets('113 learning path', (t) async {
    await scene(
      t,
      '113-learning-path',
      base,
      tab: 2,
      after: (t) async {
        final nav = t.state<NavigatorState>(find.byType(Navigator).first);
        nav.push(
          MaterialPageRoute(
            builder: (_) => PathScreen(
              services: t.widget<MuslimApp>(find.byType(MuslimApp)).services,
              onOpenTab: (_) {},
            ),
          ),
        );
        for (var i = 0; i < 20; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await t.pump(const Duration(milliseconds: 50));
        }
        await t.tap(find.byKey(const Key('path-mark-wudu')));
        await t.pump(const Duration(milliseconds: 300));
      },
    );
  });
  testWidgets('109 stories hub', (t) async {
    await scene(
      t,
      '109-stories-hub',
      base,
      tab: 0,
      after: (t) async {
        final nav = t.state<NavigatorState>(find.byType(Navigator).first);
        nav.push(MaterialPageRoute(builder: (_) => const StoriesHubScreen()));
        for (var i = 0; i < 30; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await t.pump(const Duration(milliseconds: 50));
        }
      },
    );
  });
  testWidgets('104 caliphs list', (t) async {
    await scene(
      t,
      '104-caliphs-list',
      base,
      tab: 0,
      after: (t) =>
          openStories(t, kind: StoryKind.caliphs, probe: 'Umar ibn al-Khattab'),
    );
  });
  testWidgets('105 caliph story reader', (t) async {
    await scene(
      t,
      '105-caliph-story-umar',
      base,
      tab: 0,
      after: (t) => openStories(
        t,
        kind: StoryKind.caliphs,
        probe: 'Umar ibn al-Khattab',
        chapter: 'Umar ibn al-Khattab',
        scroll: 600,
      ),
    );
  });
  testWidgets('106 women list', (t) async {
    await scene(
      t,
      '106-women-list',
      base,
      tab: 0,
      after: (t) =>
          openStories(t, kind: StoryKind.women, probe: 'Aaminah bint Wahb'),
    );
  });
  testWidgets('107 women story reader dark', (t) async {
    await scene(
      t,
      '107-women-story-khadeejah-dark',
      base,
      tab: 0,
      mode: ThemeMode.dark,
      after: (t) => openStories(
        t,
        kind: StoryKind.women,
        probe: 'Aaminah bint Wahb',
        chapter: 'Khadeejah bint Khuwaylid',
        scroll: 300,
      ),
    );
  });
  testWidgets('96 stories list', (t) async {
    await scene(t, '96-stories-list', base, tab: 0, after: openStories);
  });
  testWidgets('97 story reader', (t) async {
    await scene(
      t,
      '97-story-reader-yusuf',
      base,
      tab: 0,
      after: (t) =>
          openStories(t, chapter: 'Prophet Yusuf (Joseph)', scroll: 520),
    );
  });
  testWidgets('110 story reader arabic text', (t) async {
    await scene(
      t,
      '110-story-reader-arabic-text',
      base,
      tab: 0,
      after: (t) async {
        await openStories(t, chapter: 'Prophet Yusuf (Joseph)');
        for (var i = 0; i < 40; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await t.pump(const Duration(milliseconds: 50));
          if (find.byKey(const Key('story-lang-ar')).evaluate().isNotEmpty)
            break;
        }
        await t.tap(find.byKey(const Key('story-lang-ar')));
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        await t.drag(find.byType(ListView).first, const Offset(0, -520));
        await t.pump(const Duration(milliseconds: 300));
      },
    );
  });
  for (final (name, kind, chapter, probe) in [
    ('111-women-arabic-text', StoryKind.women, "Umm Ma'bad", 'Aaminah'),
    (
      '112-caliphs-arabic-text',
      StoryKind.caliphs,
      'Umar ibn al-Khattab',
      'Abu Bakr',
    ),
  ]) {
    testWidgets(name, (t) async {
      await scene(
        t,
        name,
        base,
        tab: 0,
        mode: ThemeMode.dark,
        after: (t) async {
          await openStories(t, kind: kind, chapter: chapter, probe: probe);
          for (var i = 0; i < 40; i++) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)),
            );
            await t.pump(const Duration(milliseconds: 50));
            if (find.byKey(const Key('story-lang-ar')).evaluate().isNotEmpty) {
              break;
            }
          }
          await t.tap(find.byKey(const Key('story-lang-ar')));
          for (var i = 0; i < 8; i++) {
            await t.pump(const Duration(milliseconds: 100));
          }
          await t.drag(find.byType(ListView).first, const Offset(0, -420));
          await t.pump(const Duration(milliseconds: 300));
        },
      );
    });
  }
  testWidgets('98 story reader dark arabic ui', (t) async {
    await scene(
      t,
      '98-story-reader-ar-dark',
      base,
      tab: 0,
      locale: 'ar',
      mode: ThemeMode.dark,
      after: (t) => openStories(t, chapter: 'Prophet Muhammad'),
    );
  });
  Future<void> openSahaba(
    WidgetTester t, {
    String? person,
    bool stories = false,
    String? chapter,
  }) async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute(
        builder: (_) => stories
            ? const StoriesScreen(kind: StoryKind.sahaba)
            : const SahabaScreen(),
      ),
    );
    final probe = stories ? 'The Light They Followed' : 'Abu Bakr as-Siddiq';
    for (var i = 0; i < 40; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 50));
      if (find.text(probe).evaluate().isNotEmpty) break;
    }
    final target = person ?? chapter;
    if (target != null) {
      await t.tap(find.text(target).first);
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
  }

  testWidgets('99 companions', (t) async {
    await scene(t, '99-companions', base, tab: 0, after: openSahaba);
  });
  testWidgets('100 companion page', (t) async {
    await scene(
      t,
      '100-companion-abu-bakr',
      base,
      tab: 0,
      after: (t) => openSahaba(t, person: 'Abu Bakr as-Siddiq'),
    );
  });
  testWidgets('101 sahaba story reader', (t) async {
    await scene(
      t,
      '101-companion-story',
      base,
      tab: 0,
      after: (t) => openSahaba(t, stories: true, chapter: "Mus'ab Ibn `Umair"),
    );
  });
  testWidgets('102 prophet story with verse card', (t) async {
    await scene(
      t,
      '102-story-with-verse',
      base,
      tab: 0,
      after: (t) async {
        await openStories(t, chapter: 'Prophet Adam');
        await t.scrollUntilVisible(
          find.textContaining('Quran 2:30'),
          200,
          maxScrolls: 200,
          scrollable: find
              .descendant(
                of: find.byType(StoryReaderScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await t.drag(
          find
              .descendant(
                of: find.byType(StoryReaderScreen),
                matching: find.byType(Scrollable),
              )
              .first,
          const Offset(0, 120),
        );
        await t.pump(const Duration(milliseconds: 300));
      },
    );
  });
  testWidgets('103 prophet story with hadith card', (t) async {
    await scene(
      t,
      '103-story-with-hadith',
      base,
      tab: 0,
      after: (t) async {
        await openStories(t, chapter: "Prophet Isma'il (Ishmael)");
        await t.scrollUntilVisible(
          find.textContaining('hadith the book quotes'),
          300,
          maxScrolls: 400,
          scrollable: find
              .descendant(
                of: find.byType(StoryReaderScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await t.pump(const Duration(milliseconds: 300));
      },
    );
  });
  testWidgets('52 hadith topics', (t) async {
    await scene(t, '52-hadith-topics', base, tab: 2, after: toTopics);
  });
  testWidgets('53 hadith topic results', (t) async {
    await scene(
      t,
      '53-hadith-topic-generosity-dark',
      base,
      tab: 2,
      mode: ThemeMode.dark,
      after: (t) async {
        await toTopics(t);
        await t.tap(find.text('Generosity and charity'));
        await t.pumpAndSettle();
        expect(find.textContaining('hadith found in'), findsOneWidget);
      },
    );
  });
  testWidgets('54 hadith topics arabic', (t) async {
    await scene(
      t,
      '54-hadith-topics-arabic',
      base,
      tab: 2,
      locale: 'ar',
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('الحديث'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('الحديث').last);
        await t.pumpAndSettle();
        await t.tap(find.text('ابحث بالموضوع أو الشعور'));
        await t.pumpAndSettle();
        await t.tap(find.text('أشعر بالحزن أو القلق'));
        await t.pumpAndSettle();
      },
    );
  });
}
