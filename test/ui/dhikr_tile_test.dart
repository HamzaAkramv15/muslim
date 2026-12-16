import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/features/adhkar/adhkar.dart';
import 'package:muslim/features/adhkar/adhkar_tracker.dart';
import 'package:muslim/l10n/app_localizations.dart';
import 'package:muslim/ui/adhkar_screen.dart';

import '../support/test_services.dart';

void main() {
  for (final loc in ['en', 'ar']) {
    testWidgets('a dhikr with a count fits a narrow phone ($loc)', (
      tester,
    ) async {
      unmountOnTearDown(tester);
      final s = await tester.runAsync(testServices);
      final cats = parseAdhkar(
        File('assets/data/adhkar.json').readAsStringSync(),
        expectedSha256: File('assets/data/adhkar.sha256').readAsStringSync(),
      );
      final d = [for (final c in cats) ...c.items]
          .firstWhere((d) => d.count != null);
      await tester.binding.setSurfaceSize(const Size(320, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(loc),
          theme: buildTheme(brightness: Brightness.light, languageCode: loc),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                DhikrTile(
                  dhikr: d,
                  services: s!,
                  tracker: AdhkarTracker(s.db),
                  day: '2027-01-01',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      // A layout overflow would have thrown above; the count action is there.
      expect(find.textContaining('${d.count}'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
