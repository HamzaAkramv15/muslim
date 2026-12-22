import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/prophets/prophets_data.dart';
import '../features/sahaba/sahaba_data.dart';
import '../features/prayer/prayer_guide.dart' show GuideHadith;
import '../features/stories/stories_data.dart';
import '../l10n/app_localizations.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;
import 'prophets_screen.dart';
import 'sahaba_screen.dart';

const _scenes = [
  'assets/images/scenes/desert_ruins_oasis.webp',
  'assets/images/scenes/desert_city_dusk.webp',
  'assets/images/scenes/watercolor_courtyard.webp',
];

/// Ibn Kathir's Stories of the Prophets, one chapter per prophet, ending with
/// the Prophet Muhammad's life. The text is the book's own.
class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key, this.sahaba = false});

  /// False: Ibn Kathir's Stories of the Prophets. True: Khalid Muhammad
  /// Khalid's Men Around the Messenger (the Companions).
  final bool sahaba;

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  late final _book = loadStories(
    rootBundle,
    widget.sahaba ? 'sahaba_stories' : 'stories',
  );
  StoriesProgress? _progress;

  @override
  void initState() {
    super.initState();
    StoriesProgress.load().then((p) {
      if (mounted) setState(() => _progress = p);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: FutureBuilder<StoriesBook>(
        future: _book,
        builder: (context, snap) {
          final b = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: widget.sahaba ? l.sahabaStoriesTitle : l.storiesTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/night_arch_crescent.webp'
                    : 'assets/images/scenes/desert_city_dusk.webp',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.page,
                  Space.m,
                  Space.page,
                  Space.s,
                ),
                child: Text(
                  widget.sahaba ? l.sahabaStoriesIntro : l.storiesIntro,
                  style: t.bodyMedium,
                ),
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (b == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                for (var i = 0; i < b.chapters.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.l,
                      vertical: 3,
                    ),
                    child: CreamCard(
                      radius: 16,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StoryReaderScreen(
                              book: b,
                              chapter: b.chapters[i],
                              sahaba: widget.sahaba,
                              image: _scenes[i % _scenes.length],
                            ),
                          ),
                        );
                        final p = await StoriesProgress.load();
                        if (mounted) setState(() => _progress = p);
                      },
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: Space.m,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text('${i + 1}', style: t.labelMedium),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.chapters[i].title, style: t.titleSmall),
                                Text(
                                  l.storiesMinutes(b.chapters[i].minutes),
                                  style: t.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (_progress?.read.contains(b.chapters[i].id) ??
                              false)
                            Icon(Icons.check_circle, color: c.primary),
                          Icon(Icons.chevron_right, color: c.quiet),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.l,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    widget.sahaba ? l.sahabaStoriesNote : l.storiesNote,
                    textAlign: TextAlign.center,
                    style: t.labelMedium!.copyWith(color: c.quiet),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({
    super.key,
    required this.book,
    required this.chapter,
    required this.image,
    this.sahaba = false,
  });
  final bool sahaba;
  final StoriesBook book;
  final StoryChapter chapter;
  final String image;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  StoriesProgress? _progress;

  @override
  void initState() {
    super.initState();
    StoriesProgress.load().then((p) {
      if (mounted) setState(() => _progress = p);
    });
  }

  Future<void> _openHadith() async {
    if (widget.sahaba) {
      final data = await loadSahaba(rootBundle);
      final p = data.people
          .where((p) => p.id == widget.chapter.prophetId)
          .firstOrNull;
      if (p == null || !mounted) return;
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => CompanionScreen(person: p)));
      return;
    }
    final data = await loadProphets(rootBundle);
    final p = data.prophets
        .where((p) => p.id == widget.chapter.prophetId)
        .firstOrNull;
    if (p == null || !mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ProphetScreen(prophet: p)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ch = widget.chapter;
    final blocks = _rows(ch);
    final isRead = _progress?.read.contains(ch.id) ?? false;
    // header + source card + optional hadith row + blocks + footer
    final head = ch.prophetId != null ? 3 : 2;
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: Space.huge),
        itemCount: head + blocks.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return PageHeader(title: ch.title, back: true, image: widget.image);
          }
          if (i == 1) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.l,
                Space.m,
                Space.l,
                Space.m,
              ),
              child: CreamCard(
                padding: const EdgeInsets.all(Space.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.storiesSourceTitle, style: t.titleSmall),
                    const SizedBox(height: Space.xs),
                    Text(
                      l.storiesSourceLine(
                        widget.book.title,
                        widget.book.author,
                        widget.book.edition,
                      ),
                      textDirection: TextDirection.ltr,
                      style: t.bodySmall,
                    ),
                    const SizedBox(height: Space.s),
                    Text(
                      widget.sahaba ? l.sahabaClassNote : l.storiesClassNote,
                      style: t.bodySmall,
                    ),
                    const SizedBox(height: Space.s),
                    Text(l.storiesEnglishOnly, style: t.bodySmall),
                  ],
                ),
              ),
            );
          }
          if (head == 3 && i == 2) {
            return HairlineRow(
              leading: Icon(Icons.format_quote, color: c.primary),
              title: l.storiesHadithRow(ch.title),
              subtitle: widget.sahaba
                  ? l.sahabaHadithRowNote
                  : l.storiesHadithRowNote,
              onTap: _openHadith,
            );
          }
          if (i == head + blocks.length) {
            return Padding(
              padding: const EdgeInsets.all(Space.page),
              child: FilledButton.tonalIcon(
                key: const Key('story-read'),
                onPressed: () async {
                  final p = _progress ?? await StoriesProgress.load();
                  await p.toggle(ch.id);
                  if (mounted) setState(() => _progress = p);
                },
                icon: Icon(isRead ? Icons.check_circle : Icons.circle_outlined),
                label: Text(isRead ? l.storiesMarkedRead : l.storiesMarkRead),
              ),
            );
          }
          final row = blocks[i - head];
          if (row.verse != null) return _verseCard(context, row.verse!, c, t);
          if (row.hadith != null) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.l,
                vertical: Space.xs,
              ),
              child: GuideHadithCard(row.hadith!),
            );
          }
          final b = row.block!;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              Space.page,
              b.isHeading ? Space.l : 0,
              Space.page,
              b.isHeading ? Space.xs : Space.s,
            ),
            child: Text(
              b.text,
              textDirection: TextDirection.ltr,
              style: b.isHeading
                  ? t.titleMedium
                  : t.bodyLarge!.copyWith(height: 1.65),
            ),
          );
        },
      ),
    );
  }

  List<_Row> _rows(StoryChapter ch) => [
    for (final b in ch.blocks) ...[
      _Row(block: b),
      for (final v in b.verses) _Row(verse: v),
      for (final h in b.hadith) _Row(hadith: h),
    ],
  ];

  Widget _verseCard(
    BuildContext context,
    StoryVerse v,
    AppColors c,
    TextTheme t,
  ) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.xs,
      ),
      child: CreamCard(
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.storiesVerseCaption(v.ref),
              style: t.labelMedium!.copyWith(color: c.accentText),
            ),
            const SizedBox(height: Space.s),
            Text(
              v.arabic.join(' '),
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppType.quran,
                fontSize: 22,
                height: 1.9,
                color: c.ink,
              ),
            ),
            const SizedBox(height: Space.s),
            Text(v.english.join(' '), style: t.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _Row {
  const _Row({this.block, this.verse, this.hadith});
  final StoryBlock? block;
  final StoryVerse? verse;
  final GuideHadith? hadith;
}
