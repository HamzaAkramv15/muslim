import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/features/links/verse_links.dart';
import 'package:muslim/l10n/app_localizations.dart';
import 'package:muslim/ui/reader_screen.dart';

import '../support/test_services.dart';
import 'reader_test.dart' show FakePlayer;

Widget host(Widget child) => MaterialApp(
  theme: buildTheme(brightness: Brightness.light, languageCode: 'en'),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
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
}
