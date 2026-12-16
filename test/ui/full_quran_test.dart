import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/l10n/app_localizations.dart';
import 'package:muslim/ui/full_quran_screen.dart';

import '../support/test_services.dart';

Widget host(Widget child) => MaterialApp(
  locale: const Locale('en'),
  theme: buildTheme(brightness: Brightness.light, languageCode: 'en'),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  testWidgets(
    'Full Quran has the reader features: verse actions, bookmark, reading options, play surah',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(() async {
        final x = await testServices();
        await preloadTranslations(x);
        return x;
      });
      await tester.pumpWidget(
        host(FullQuranScreen(services: s!, startAt: (112, 1))),
      );
      await tester.pumpAndSettle();

      // Tapping a verse offers the same actions as the reader.
      final verse = s.quran
          .firstWhere((a) => a.surah == 112 && a.ayah == 2)
          .text;
      await tester.tap(
        find
            .textContaining(
              verse.substring(0, verse.length - 1),
              findRichText: true,
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Play only this verse'), findsOneWidget);
      expect(
        find.text('Play from this verse to the end of the surah'),
        findsOneWidget,
      );
      expect(find.text('Explanation and translations'), findsOneWidget);
      expect(find.text('Copy reference'), findsOneWidget);
      await tester.tap(find.text('Bookmark'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark), findsOneWidget);

      // Reading options (text size, translations) are in the app bar.
      await tester.tap(find.byIcon(Icons.text_fields));
      await tester.pumpAndSettle();
      expect(find.text('Show translations'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
    },
  );

  testWidgets(
    'the stop sign can be placed on a verse, is shown there, and removed again',
    (tester) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(() async {
        final x = await testServices();
        await preloadTranslations(x);
        return x;
      });
      await tester.pumpWidget(
        host(FullQuranScreen(services: s!, startAt: (112, 1))),
      );
      await tester.pumpAndSettle();
      final verse = s.quran
          .firstWhere((a) => a.surah == 112 && a.ayah == 2)
          .text;
      Future<void> openMenu() async {
        await tester.tap(
          find
              .textContaining(
                verse.substring(0, verse.length - 1),
                findRichText: true,
              )
              .first,
        );
        await tester.pumpAndSettle();
      }

      expect(s.settings.value.stop, isNull);
      await openMenu();
      await tester.tap(find.text('Mark where I stopped'));
      await tester.pumpAndSettle();
      expect(s.settings.value.stop, (112, 2));
      expect(
        find.text('Where I stopped'),
        findsOneWidget,
      ); // the banner above the verse
      await tester.pump(
        const Duration(seconds: 5),
      ); // let the confirmation message go
      await tester.pumpAndSettle();
      await openMenu();
      expect(find.text('Remove my stop sign'), findsOneWidget);
      await tester.tap(find.text('Remove my stop sign'));
      await tester.pumpAndSettle();
      expect(s.settings.value.stop, isNull);
      expect(find.text('Where I stopped'), findsNothing);
    },
  );
}
