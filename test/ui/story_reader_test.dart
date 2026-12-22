import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/features/stories/narrator.dart';
import 'package:muslim/features/stories/stories_data.dart';
import 'package:muslim/l10n/app_localizations.dart';
import 'package:muslim/ui/stories_screen.dart';

StoriesBook _load(String name) => parseStories(
  File('assets/data/$name.json').readAsStringSync(),
  expectedSha256: File('assets/data/$name.sha256').readAsStringSync(),
);

class FakeNarrator implements Narrator {
  List<String>? read;
  String? language;
  bool stopped = false;
  bool hasVoice = true;
  @override
  Future<bool> speak(List<String> paragraphs, String language) async {
    read = paragraphs;
    this.language = language;
    return hasVoice;
  }

  @override
  Future<void> stop() async => stopped = true;
}

Widget _host(Widget child) => MaterialApp(
  theme: buildTheme(brightness: Brightness.light, languageCode: 'en'),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  test('narration chunks keep order, stay under the limit, lose no text', () {
    final long = List.filled(40, 'A sentence of some length here.').join(' ');
    final chunks = narrationChunks(['First.', long, 'Last.'], max: 300);
    expect(chunks.first, startsWith('First.'));
    expect(chunks.last, endsWith('Last.'));
    expect(chunks.every((c) => c.length <= 340), isTrue);
    final words = chunks.join(' ').split(RegExp(r'\s+')).length;
    expect(words, 1 + 40 * 6 + 1);
  });

  testWidgets(
    'reader: listen reads the chapter, language toggle and chapter nav',
    (t) async {
      t.view.physicalSize = const Size(430, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final en = _load('stories');
      final ar = _load('stories_ar');
      final nar = FakeNarrator();
      final i = en.chapters.indexWhere((c) => c.id == 'nuh');
      await t.pumpWidget(
        _host(
          StoryReaderScreen(
            book: en,
            chapter: en.chapters[i],
            index: i,
            arabic: ar,
            narrator: nar,
            image: 'assets/images/scenes/desert_city_dusk.webp',
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Chapter 3 of 29 · 0% read'), findsOneWidget);
      await t.tap(find.byKey(const Key('story-listen')));
      await t.pump();
      expect(nar.language, 'en-US');
      expect(nar.read, isNotEmpty);
      // switch to Arabic and listen: the Arabic text is read with the ar voice
      await t.tap(find.byKey(const Key('story-lang-ar')));
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const Key('story-listen')));
      await t.pump();
      expect(nar.language, 'ar');
      expect(nar.read!.first, isNot(equals(en.chapters[i].blocks.first.text)));
      // no voice installed: the reader says so
      nar.hasVoice = false;
      await t.tap(find.byKey(const Key('story-listen')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('no voice installed'), findsOneWidget);
    },
  );
}
