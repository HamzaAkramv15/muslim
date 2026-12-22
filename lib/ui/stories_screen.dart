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

/// Which story book a screen shows. Each has its own asset in assets/data.
enum StoryKind {
  prophets('stories'),
  sahaba('sahaba_stories'),
  caliphs('caliphs_stories'),
  women('women_stories');

  const StoryKind(this.asset);
  final String asset;

  /// True for books whose chapters link to a Companion's hadith page.
  bool get companions => this != prophets;
}

/// Illustrations cropped from the design sheet, used as mood art only.
const _thumbs = [
  'story_book',
  'story_traveler',
  'story_bird',
  'story_river',
  'story_boy',
];

String _thumbFor(StoryChapter ch, int i) =>
    ch.id == 'nuh' ? 'story_ark' : _thumbs[i % _thumbs.length];

/// A story book: one chapter per person, in the book's own words.
class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key, this.kind = StoryKind.prophets});
  final StoryKind kind;

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  late final _book = loadStories(rootBundle, widget.kind.asset);
  StoriesProgress? _progress;

  @override
  void initState() {
    super.initState();
    StoriesProgress.load().then((p) {
      if (mounted) setState(() => _progress = p);
    });
  }

  String _title(AppLocalizations l) => switch (widget.kind) {
    StoryKind.prophets => l.storiesTitle,
    StoryKind.sahaba => l.sahabaStoriesTitle,
    StoryKind.caliphs => l.caliphsStoriesTitle,
    StoryKind.women => l.womenStoriesTitle,
  };
  String _intro(AppLocalizations l) => switch (widget.kind) {
    StoryKind.prophets => l.storiesIntro,
    StoryKind.sahaba => l.sahabaStoriesIntro,
    StoryKind.caliphs => l.caliphsStoriesIntro,
    StoryKind.women => l.womenStoriesIntro,
  };
  String _note(AppLocalizations l) => switch (widget.kind) {
    StoryKind.prophets => l.storiesNote,
    StoryKind.sahaba => l.sahabaStoriesNote,
    StoryKind.caliphs => l.caliphsStoriesNote,
    StoryKind.women => l.womenStoriesNote,
  };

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
                title: _title(l),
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
                child: Text(_intro(l), style: t.bodyMedium),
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
                _featured(context, b, l, c, t),
                for (var i = 0; i < b.chapters.length; i++) ...[
                  if (b.chapters[i].group != null &&
                      (i == 0 ||
                          b.chapters[i - 1].group != b.chapters[i].group))
                    SectionTitle(b.chapters[i].group!),
                  _chapterRow(context, b, i, l, c, t),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.l,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    _note(l),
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

  Future<void> _open(StoriesBook b, int i) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoryReaderScreen(
          book: b,
          chapter: b.chapters[i],
          kind: widget.kind,
          image: _scenes[i % _scenes.length],
        ),
      ),
    );
    final p = await StoriesProgress.load();
    if (mounted) setState(() => _progress = p);
  }

  /// The first chapter not yet marked read (or the first one), in a dark card.
  Widget _featured(
    BuildContext context,
    StoriesBook b,
    AppLocalizations l,
    AppColors c,
    TextTheme t,
  ) {
    var i = b.chapters.indexWhere(
      (ch) => !(_progress?.read.contains(ch.id) ?? false),
    );
    final started = i > 0;
    if (i < 0) i = 0;
    final ch = b.chapters[i];
    final sections = ch.blocks.where((x) => x.isHeading).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.s),
      child: Container(
        key: const Key('story-featured'),
        decoration: BoxDecoration(
          color: c.panel,
          borderRadius: BorderRadius.circular(Radii.card),
        ),
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (started ? l.storiesNextUp : l.storiesStartHere)
                            .toUpperCase(),
                        style: t.labelMedium!.copyWith(color: c.accent),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        ch.title,
                        textDirection: TextDirection.ltr,
                        style: t.titleLarge!.copyWith(color: c.onPanel),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        [
                          l.storiesMinutes(ch.minutes),
                          if (sections > 0) l.storiesSectionCount(sections),
                        ].join('  ·  '),
                        style: t.bodySmall!.copyWith(color: c.onPanelQuiet),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Space.m),
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.field),
                  child: ExcludeSemantics(
                    child: Image.asset(
                      'assets/images/art/story_book.png',
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.m),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('story-featured-read'),
                style: FilledButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: c.ink,
                ),
                onPressed: () => _open(b, i),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l.storiesReadStory),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chapterRow(
    BuildContext context,
    StoriesBook b,
    int i,
    AppLocalizations l,
    AppColors c,
    TextTheme t,
  ) {
    final ch = b.chapters[i];
    final read = _progress?.read.contains(ch.id) ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 3),
      child: CreamCard(
        radius: 16,
        onTap: () => _open(b, i),
        padding: const EdgeInsets.all(Space.s),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.field),
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/images/art/${_thumbFor(ch, i)}.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ch.title,
                    textDirection: TextDirection.ltr,
                    style: t.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(l.storiesMinutes(ch.minutes), style: t.bodySmall),
                ],
              ),
            ),
            if (read) Icon(Icons.check_circle, color: c.primary),
            Icon(Icons.chevron_right, color: c.quiet),
          ],
        ),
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
    this.kind = StoryKind.prophets,
  });
  final StoryKind kind;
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
    if (widget.kind.companions) {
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

  String _classNote(AppLocalizations l) => switch (widget.kind) {
    StoryKind.prophets => l.storiesClassNote,
    StoryKind.sahaba => l.sahabaClassNote,
    StoryKind.caliphs => l.caliphsClassNote,
    StoryKind.women => l.womenClassNote,
  };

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
                    Text(_classNote(l), style: t.bodySmall),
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
              subtitle: widget.kind.companions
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
