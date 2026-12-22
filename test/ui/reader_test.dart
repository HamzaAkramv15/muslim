import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/links/verse_links.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/features/audio/reciters.dart';
import 'package:muslim/features/quran/surah_info.dart';
import 'package:muslim/features/settings/settings.dart';
import 'package:muslim/ui/ayah_player.dart';
import 'package:muslim/ui/reader_screen.dart';
import 'package:muslim/core/design/components.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/l10n/app_localizations.dart';

import '../support/test_services.dart';

class FakePlayer extends AyahPlayer {
  FakePlayer({this.isSupported = true});
  final bool isSupported;
  int? playedAyah;
  bool? lastOnlyThis;
  (int?, int?) lastEnd = (null, null);
  @override
  bool get supported => isSupported;
  @override
  bool get playing => playedAyah != null;
  @override
  int? get currentSurah => playedAyah == null ? null : 112;
  @override
  int? get currentAyah => playedAyah;
  @override
  Future<void> playFrom({
    required Reciter reciter,
    required Map<int, int> counts,
    required int surah,
    required int ayah,
    downloader,
    bool onlyThis = false,
    int? endSurah,
    int? endAyah,
  }) async {
    playedAyah = ayah;
    lastOnlyThis = onlyThis;
    lastEnd = (endSurah, endAyah);
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    playedAyah = null;
    notifyListeners();
  }
}

Widget host(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  theme: buildTheme(
    brightness: Brightness.light,
    languageCode: locale.languageCode,
  ),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  // ReaderScreen reads adhkar.json (for verse-to-hadith links). The asset
  // bundle keeps the FIRST read of a file, so make it here in real time, never
  // inside a test's fake clock (that read would never complete).
  setUpAll(() async {
    await rootBundle.loadString('assets/data/adhkar.json');
    await rootBundle.loadString('assets/data/adhkar.sha256');
  });

  testWidgets(
    'reader shows the unmodified Arabic and an attributed translation',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(() async {
        final x = await testServices();
        await preloadTranslations(x);
        return x;
      });
      final a1 = s!.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1);
      final parts = splitBasmala(a1, s.basmala);
      await tester.pumpWidget(
        host(ReaderScreen(services: s, surah: 112, player: FakePlayer())),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(parts.rest, findRichText: true),
        findsOneWidget,
      );
      expect(find.text(parts.basmala!), findsOneWidget); // header, once
      expect('${parts.basmala} ${parts.rest}', a1.text);
      expect(find.textContaining('Saheeh International'), findsWidgets);
      expect(
        find.textContaining('Say, "He is Allah, [who is] One'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Ayat al-Kursi offers the hadith that says to recite it', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices();
      await preloadTranslations(x);
      await VerseLinks.load(rootBundle); // real-time load; see test gotchas
      return x;
    });
    final a = s!.quran.firstWhere((a) => a.surah == 2 && a.ayah == 255);
    await tester.pumpWidget(
      host(
        ReaderScreen(
          services: s,
          surah: 2,
          initialAyah: 255,
          player: FakePlayer(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(
      find.textContaining(a.text.substring(0, 6), findRichText: true).first,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('A hadith about reciting this verse'), findsOneWidget);
    expect(find.textContaining('5010'), findsWidgets);
  });

  testWidgets('basmala is a surah header, not part of the numbered ayah 1', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(testServices);
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 2, player: FakePlayer())),
    );
    await tester.pumpAndSettle();
    // The header shows the basmala once, as its own text...
    expect(find.text(s.basmala), findsOneWidget);
    // ...and the ayah block holds only the rest plus its end marker.
    expect(find.textContaining('الٓمٓ', findRichText: true), findsOneWidget);
    expect(find.textContaining(s.basmala, findRichText: true), findsOneWidget);
  });

  testWidgets('surah 1 has no header: its basmala is the numbered ayah 1', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(testServices);
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 1, player: FakePlayer())),
    );
    await tester.pumpAndSettle();
    expect(find.text(s.basmala), findsNothing);
    expect(find.textContaining(s.basmala, findRichText: true), findsOneWidget);
  });

  testWidgets('a surah-only reciter shows the Tanzil credit and the note', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(
      () => testServices(
        settings: const Settings(reciterId: 'ar.yasseraldossari'),
      ),
    );
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 112, player: FakePlayer())),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('Tanzil Project'), 500);
    expect(find.textContaining('Tanzil Project'), findsOneWidget);
    expect(find.textContaining('whole-surah files only'), findsOneWidget);
  });

  testWidgets(
    'a stand-in reciter is used for this reading only and never saved as the default',
    (tester) async {
      unmountOnTearDown(tester);
      final raw = await tester.runAsync(
        () => File('assets/data/reciters_mp3quran.json').readAsString(),
      );
      allReciters = [...reciters, ...parseReciterCatalogue(raw!)];
      addTearDown(() => allReciters = List.of(reciters));
      final partial = allReciters.firstWhere(
        (r) => r.surahs != null && !r.hasSurah(112),
      );
      final s = await tester.runAsync(() async {
        final x = await testServices(settings: Settings(reciterId: partial.id));
        await preloadTranslations(x);
        return x;
      });
      final player = FakePlayer();
      await tester.pumpWidget(
        host(ReaderScreen(services: s!, surah: 112, player: player)),
      );
      await tester.pumpAndSettle();
      final first = s.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1);
      final rest = splitBasmala(first, s.basmala).rest;
      await tester.tap(
        find.textContaining(rest.substring(0, 6), findRichText: true).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play the surah'));
      await tester.pumpAndSettle();
      expect(find.text('Listen with one of these instead'), findsOneWidget);
      expect(find.textContaining('stays your default'), findsOneWidget);
      await tester.tap(find.byType(HairlineRow).first);
      await tester.pumpAndSettle();
      expect(player.playedAyah, 1);
      expect(s.settings.value.reciterId, partial.id);
    },
  );

  testWidgets('each chosen translation is shown with its own translator', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices(
        settings: const Settings(translationIds: ['en.sahih', 'tr.diyanet']),
      );
      await preloadTranslations(x);
      return x;
    });
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 112, player: FakePlayer())),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Saheeh International'), findsWidgets);
    expect(find.textContaining('Diyanet'), findsWidgets);
  });

  testWidgets('bookmark is saved to the database and can be removed', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices();
      await preloadTranslations(x);
      return x;
    });
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 112, player: FakePlayer())),
    );
    await tester.pumpAndSettle();
    final first = s.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1);
    final rest = splitBasmala(first, s.basmala).rest;
    await tester.tap(
      find.textContaining(rest.substring(0, 6), findRichText: true).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookmark'));
    await tester.pumpAndSettle();
    var rows = await tester.runAsync(() => s.db.select(s.db.bookmarks).get());
    expect(rows!.map((r) => r.itemId), ['quran:112:1']);
    await tester.tap(
      find.textContaining(rest.substring(0, 6), findRichText: true).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove bookmark'));
    await tester.pumpAndSettle();
    rows = await tester.runAsync(() => s.db.select(s.db.bookmarks).get());
    expect(rows, isEmpty);
  });

  testWidgets(
    'tapping an ayah shows its actions and no buttons sit on the page',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(() async {
        final x = await testServices();
        await preloadTranslations(x);
        return x;
      });
      await tester.pumpWidget(
        host(ReaderScreen(services: s!, surah: 112, player: FakePlayer())),
      );
      await tester.pumpAndSettle();
      // Only the surah title carries a play hint (tap it to hear the whole surah).
      expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border), findsNothing);
      final rest = splitBasmala(
        s.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1),
        s.basmala,
      ).rest;
      await tester.tap(
        find.textContaining(rest.substring(0, 6), findRichText: true).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Play only this verse'), findsOneWidget);
      expect(
        find.text('Play from this verse to the end of the surah'),
        findsOneWidget,
      );
      expect(find.text('Bookmark'), findsOneWidget);
      expect(find.text('Copy reference'), findsOneWidget);
    },
  );

  testWidgets('opening a surah records the reading position', (tester) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices();
      await preloadTranslations(x);
      return x;
    });
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 36, player: FakePlayer())),
    );
    await tester.pumpAndSettle();
    await tester.pump(
      const Duration(milliseconds: 600),
    ); // saved once the page has settled
    expect(s.settings.value.lastRead, (36, 1));
  });

  testWidgets(
    'unsupported audio platform says so instead of failing silently',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(() async {
        final x = await testServices();
        await preloadTranslations(x);
        return x;
      });
      await tester.pumpWidget(
        host(
          ReaderScreen(
            services: s!,
            surah: 112,
            player: FakePlayer(isSupported: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rest = splitBasmala(
        s.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1),
        s.basmala,
      ).rest;
      await tester.tap(
        find.textContaining(rest.substring(0, 6), findRichText: true).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play only this verse'));
      await tester.pump();
      expect(
        find.text('Audio playback is not supported on this platform yet.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Arabic locale renders the reader right-to-left', (tester) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices();
      await preloadTranslations(x);
      return x;
    });
    await tester.pumpWidget(
      host(
        ReaderScreen(services: s!, surah: 112, player: FakePlayer()),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(Scaffold));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(find.textContaining('الترجمة'), findsWidgets);
  });

  for (final target in [(2, 255), (2, 286), (18, 10), (3, 190)]) {
    testWidgets(
      'opening ${target.$1}:${target.$2} scrolls to exactly that ayah',
      (tester) async {
        unmountOnTearDown(tester);
        final s = await tester.runAsync(() async {
          final x = await testServices();
          await preloadTranslations(x);
          return x;
        });
        final a = s!.quran.firstWhere(
          (q) => q.surah == target.$1 && q.ayah == target.$2,
        );
        final probe = splitBasmala(a, s.basmala).rest.substring(0, 12);
        await tester.binding.setSurfaceSize(const Size(430, 900));
        await tester.pumpWidget(
          host(
            ReaderScreen(
              services: s,
              surah: target.$1,
              initialAyah: target.$2,
              player: FakePlayer(),
            ),
          ),
        );
        await tester.pumpAndSettle(const Duration(seconds: 4));
        expect(
          find.textContaining(probe, findRichText: true),
          findsWidgets,
          reason:
              'ayah ${target.$1}:${target.$2} must be on screen after opening',
        );
        // And the start of the surah (the header) is not what we landed on.
        expect(find.byType(SurahCartouche).evaluate().isEmpty, isTrue);
      },
    );
  }

  testWidgets('a verse can be played alone or from there to the end', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices();
      await preloadTranslations(x);
      return x;
    });
    final fake = FakePlayer();
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 112, player: fake)),
    );
    await tester.pumpAndSettle();
    final rest = splitBasmala(
      s.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1),
      s.basmala,
    ).rest;
    await tester.tap(
      find.textContaining(rest.substring(0, 6), findRichText: true).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play only this verse'));
    await tester.pumpAndSettle();
    expect(fake.playedAyah, 1);
    expect(fake.lastOnlyThis, isTrue);
    await fake.stop();
    await tester.pumpAndSettle();
    await tester.tap(
      find.textContaining(rest.substring(0, 6), findRichText: true).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play from this verse to the end of the surah'));
    await tester.pumpAndSettle();
    expect(fake.playedAyah, 1);
    expect(fake.lastOnlyThis, isFalse);
  });

  testWidgets('tapping the surah title asks before playing the whole surah', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices();
      await preloadTranslations(x);
      return x;
    });
    final fake = FakePlayer();
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 112, player: fake)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_circle_outline));
    await tester.pumpAndSettle();
    expect(find.textContaining('Listen to all of'), findsOneWidget);
    expect(
      fake.playedAyah,
      isNull,
      reason: 'nothing plays until the user says yes',
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(fake.playedAyah, isNull);
    await tester.tap(find.byIcon(Icons.play_circle_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen from the beginning'));
    await tester.pumpAndSettle();
    expect(fake.playedAyah, 1);
  });

  testWidgets('a verse can be played to the end of the juz, across surahs', (
    tester,
  ) async {
    unmountOnTearDown(tester);
    final s = await tester.runAsync(() async {
      final x = await testServices();
      await preloadTranslations(x);
      return x;
    });
    final fake = FakePlayer();
    await tester.pumpWidget(
      host(ReaderScreen(services: s!, surah: 112, player: fake)),
    );
    await tester.pumpAndSettle();
    final verse = s.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1);
    final rest = splitBasmala(verse, s.basmala).rest;
    await tester.tap(
      find.textContaining(rest.substring(0, 6), findRichText: true).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Play from this verse to the end of the surah'),
      findsOneWidget,
    );
    await tester.tap(find.text('Play from this verse to the end of juz 30'));
    await tester.pumpAndSettle();
    expect(fake.lastEnd, (
      114,
      6,
    ), reason: 'juz 30 ends at the last verse of the Quran');
  });

  testWidgets(
    'the reader can place a stop sign, and the Quran tab offers to continue from it',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(() async {
        final x = await testServices();
        await preloadTranslations(x);
        return x;
      });
      await tester.pumpWidget(
        host(ReaderScreen(services: s!, surah: 112, player: FakePlayer())),
      );
      await tester.pumpAndSettle();
      final rest = splitBasmala(
        s.quran.firstWhere((a) => a.surah == 112 && a.ayah == 1),
        s.basmala,
      ).rest;
      await tester.tap(
        find.textContaining(rest.substring(0, 6), findRichText: true).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark where I stopped'));
      await tester.pumpAndSettle();
      expect(s.settings.value.stop, (112, 1));
      expect(find.text('Where I stopped'), findsOneWidget);
    },
  );
}
