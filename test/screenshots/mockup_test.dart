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
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/location/place.dart';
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
    Season? season,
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
    await tester.pumpAndSettle();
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

  testWidgets('26 khatm setup and plan', (t) async {
    await scene(
      t,
      '26-khatm-setup',
      base,
      after: (t) async {
        await t.scrollUntilVisible(
          find.text('Reading plan'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Reading plan'));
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
          find.text('Reading plan'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Reading plan'));
        await t.pumpAndSettle();
        await t.tap(find.text('Start plan'));
        await t.pumpAndSettle();
        await t.tap(find.text('Mark as read'));
        await t.pumpAndSettle();
        expect(find.text('Read'), findsOneWidget);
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
          find.text('خطة القراءة'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('خطة القراءة'));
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
