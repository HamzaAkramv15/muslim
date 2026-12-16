import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/app.dart';
import 'package:muslim/features/settings/settings.dart';
import 'package:muslim/features/tafsir/tafsir_store.dart';
import 'package:muslim/ui/study_sheet.dart';

import '../support/test_services.dart';

void main() {
  testWidgets(
    'with Arabic chosen for the Quran, the explanation opens in Arabic even with English menus',
    (tester) async {
      unmountOnTearDown(tester);
      final requested = <String>[];
      tafsirClientFactory = () => MockClient((req) async {
        requested.add(req.url.path);
        final f = req.url.path.contains('/ar-')
            ? 'test/fixtures/tafsir_ar_muyassar_2_255.json'
            : 'test/fixtures/tafsir_en_jalalayn_2_255.json';
        return http.Response.bytes(
          File(f).readAsBytesSync(),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final s = await tester.runAsync(
        () => testServices(settings: const Settings(contentLocaleCode: 'ar')),
      );
      await tester.pumpWidget(
        MuslimApp(services: s!, locale: const Locale('en')),
      );
      await tester.pumpAndSettle();
      final ayah = s.quran.firstWhere((a) => a.surah == 2 && a.ayah == 255);
      showStudy(tester.element(find.byType(Scaffold).first), s, ayah);
      await tester.pumpAndSettle();
      expect(
        requested.any((p) => p.contains('/ar-')),
        isTrue,
        reason: '$requested',
      );
      expect(
        requested.any((p) => p.contains('/en-')),
        isFalse,
        reason: '$requested',
      );
      expect(find.text('التفسير الميسر'), findsWidgets);
      expect(
        find.text('Explanation'),
        findsWidgets,
        reason: 'sheet labels follow the menus',
      );
    },
  );
}
