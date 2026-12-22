import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/l10n/app_localizations.dart';
import 'package:muslim/ui/hifz_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_services.dart';

void main() {
  for (final loc in ['en', 'ar']) {
    testWidgets('hifz plan: start, learn a portion, see revision ($loc)', (
      tester,
    ) async {
      unmountOnTearDown(tester);
      SharedPreferences.setMockInitialValues({});
      final s = await tester.runAsync(testServices);
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      Widget app(DateTime day) => MaterialApp(
        locale: Locale(loc),
        theme: buildTheme(brightness: Brightness.light, languageCode: loc),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HifzScreen(services: s!, today: day),
      );
      await tester.pumpWidget(app(DateTime(2027, 1, 1)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byType(FilledButton));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byType(FilledButton)); // mark first portion learned
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      // The next day its first revision is due.
      await tester.pumpWidget(app(DateTime(2027, 1, 2)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
