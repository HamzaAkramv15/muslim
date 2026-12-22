import 'package:flutter/services.dart' show AssetBundle;

import '../adhkar/adhkar.dart';
import '../prayer/prayer_guide.dart';

/// A link from a verse to a hadith that the SOURCE ITSELF states: the hadith
/// says to recite this verse. Links are read from the bundled adhkar data
/// (built by tool/make_adhkar.py with a phrase check on every hadith); the app
/// never infers a link.
///
/// [provenanceClass] follows the relationship table's vocabulary
/// (established, historical, interpretation, thematic, suggested).
/// Only `established` links are ever shown. A `suggested` link is stored and
/// listed for reviewers but stays hidden until reviewed, so [visibleLinksFor]
/// drops it.
class VerseLink {
  const VerseLink({
    required this.surah,
    required this.from,
    required this.to,
    required this.hadithId,
    required this.hadith,
    required this.type,
    this.provenanceClass = 'established',
    this.sourceId = 'fawazahmed0-hadith-api',
    this.reviewStatus = 'unreviewed',
  });
  final int surah, from, to;
  final String hadithId; // e.g. bukhari:5010
  final GuideHadith hadith;
  final String type; // e.g. hadith_says_to_recite
  final String provenanceClass, sourceId, reviewStatus;

  bool covers(int s, int a) => s == surah && a >= from && a <= to;
}

/// Builds the links from parsed adhkar data.
List<VerseLink> buildVerseLinks(List<AdhkarCategory> categories) {
  final byId = {
    for (final c in categories)
      for (final d in c.items) d.id: d.hadith,
  };
  return [
    for (final c in categories)
      for (final q in c.quran)
        if (byId[q.hadithId] != null)
          VerseLink(
            surah: q.surah,
            from: q.from,
            to: q.to,
            hadithId: q.hadithId,
            hadith: byId[q.hadithId]!,
            type: 'hadith_says_to_recite',
          ),
  ];
}

/// Links a reader may see for a verse: established, with a source, and not
/// hidden. Suggested links never appear here.
List<VerseLink> visibleLinksFor(List<VerseLink> all, int surah, int ayah) => [
  for (final l in all)
    if (l.covers(surah, ayah) &&
        l.provenanceClass == 'established' &&
        l.sourceId.isNotEmpty)
      l,
];

/// Loaded once, kept for the session (a small file). Only the finished list is
/// kept, never a pending future. (The asset bundle keeps its own read of
/// adhkar.json: a test must preload that file in real time, see reader_test.)
class VerseLinks {
  static List<VerseLink>? _done;
  static Future<List<VerseLink>> load(AssetBundle bundle) async =>
      _done ??= buildVerseLinks(await loadAdhkar(bundle));
}
