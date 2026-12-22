import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';

/// A Quran passage the book cites in the paragraph it follows: Tanzil Arabic
/// and Saheeh International, both from the bundled Quran data.
class StoryVerse {
  const StoryVerse({
    required this.surah,
    required this.from,
    required this.to,
    required this.arabic,
    required this.english,
  });
  final int surah, from, to;
  final List<String> arabic, english;

  String get ref => from == to ? '$surah:$from' : '$surah:$from-$to';
}

class StoryBlock {
  const StoryBlock({
    required this.isHeading,
    required this.text,
    this.verses = const [],
    this.hadith = const [],
  });
  final bool isHeading;
  final String text;

  /// Verses the paragraph cites (by the book's own "(Ch 2:30 Quran)" marks).
  final List<StoryVerse> verses;

  /// Hadith whose wording the paragraph quotes (matched by exact wording).
  final List<GuideHadith> hadith;
}

class StoryChapter {
  const StoryChapter({
    required this.id,
    required this.title,
    required this.prophetId,
    required this.blocks,
    this.group,
  });
  final String id, title;

  /// The book's own grouping (for example "The Mothers"), when it has one.
  final String? group;

  /// The id used by the Prophets screen (Bukhari's Book of the Prophets), when
  /// that screen has this prophet.
  final String? prophetId;
  final List<StoryBlock> blocks;

  int get wordCount => blocks.fold(
    0,
    (a, b) =>
        a +
        (b.text.trim().isEmpty
            ? 0
            : b.text.trim().split(RegExp(r'\s+')).length),
  );

  /// Reading time at 200 words a minute, at least one.
  int get minutes => (wordCount / 200).ceil().clamp(1, 9999);
}

class StoriesBook {
  const StoriesBook({
    required this.title,
    required this.author,
    required this.edition,
    required this.via,
    required this.chapters,
  });
  final String title, author, edition, via;
  final List<StoryChapter> chapters;
}

/// Ibn Kathir's "Stories of the Prophets", chapters cut and re-flowed by
/// tool/make_stories.py. The words are the source file's own, unchanged.
StoriesBook parseStories(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Stories data failed its integrity check.');
  }
  final root = jsonDecode(raw) as Map<String, dynamic>;
  final b = root['book'] as Map<String, dynamic>;
  return StoriesBook(
    title: b['title'] as String,
    author: b['author'] as String,
    edition: b['edition'] as String,
    via: b['via'] as String,
    chapters: [
      for (final c in (root['chapters'] as List).cast<Map<String, dynamic>>())
        StoryChapter(
          id: c['id'] as String,
          title: c['titleEn'] as String,
          prophetId: c['prophetId'] as String?,
          group: c['group'] as String?,
          blocks: [
            for (final x in (c['blocks'] as List).cast<Map<String, dynamic>>())
              StoryBlock(
                isHeading: x['t'] == 'h',
                text: x['s'] as String,
                verses: [
                  for (final v
                      in ((x['q'] as List?) ?? const [])
                          .cast<Map<String, dynamic>>())
                    StoryVerse(
                      surah: (v['s'] as num).toInt(),
                      from: (v['from'] as num).toInt(),
                      to: (v['to'] as num).toInt(),
                      arabic: [for (final a in v['ar'] as List) a as String],
                      english: [for (final a in v['en'] as List) a as String],
                    ),
                ],
                hadith: [
                  for (final h
                      in ((x['h'] as List?) ?? const [])
                          .cast<Map<String, dynamic>>())
                    GuideHadith.fromJson(h),
                ],
              ),
          ],
        ),
    ],
  );
}

Future<StoriesBook> loadStories(
  AssetBundle bundle, [
  String asset = 'stories',
]) async => parseStories(
  await bundle.loadString('assets/data/$asset.json'),
  expectedSha256: await bundle.loadString('assets/data/$asset.sha256'),
);

/// Which chapters the reader has marked as read, kept only on this device.
class StoriesProgress {
  StoriesProgress(this.read);
  final Set<String> read;
  static const _key = 'stories.read'; // ids are unique across both books

  static Future<StoriesProgress> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return StoriesProgress((p.getStringList(_key) ?? []).toSet());
  }

  Future<void> toggle(String id, [SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    if (!read.remove(id)) read.add(id);
    await p.setStringList(_key, read.toList());
  }
}
