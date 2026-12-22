import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/prophets/prophets_data.dart';
import '../features/sahaba/sahaba_data.dart';
import '../features/prayer/prayer_guide.dart' show GuideHadith;
import '../features/stories/stories_data.dart';
import '../features/stories/narrator.dart';
import '../features/stories/story_art.dart';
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

/// The vignette for a chapter (see story_art.dart).
String _art(StoryKind k, StoryChapter ch, int i) => storyArt(k.name, ch.id, i);

/// A story book: one chapter per person, in the book's own words.
class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key, this.kind = StoryKind.prophets});
  final StoryKind kind;

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  late final _book = loadStories(rootBundle, widget.kind.asset);

  /// The Arabic edition of this book, once loaded; null when the app has none.
  StoriesBook? _arabic;

  StoriesProgress? _progress;

  @override
  void initState() {
    super.initState();
    loadStories(rootBundle, '${widget.kind.asset}_ar')
        .then((b) {
          if (mounted) setState(() => _arabic = b);
        })
        .catchError((_) {});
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
                if (widget.kind == StoryKind.caliphs) _timeline(l, c, t, b),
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
    final ar = _arabic;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoryReaderScreen(
          book: b,
          chapter: b.chapters[i],
          kind: widget.kind,
          index: i,
          arabic: ar,
          image: _scenes[i % _scenes.length],
        ),
      ),
    );
    final p = await StoriesProgress.load();
    if (mounted) setState(() => _progress = p);
  }

  /// The first chapter not yet marked read (or the first one), in a dark card.
  /// Years of rule, copied from the section headings of As-Suyuti's Tarikh
  /// al-Khulafa (Shamela 11995): Abu Bakr [11-13], Umar [13-23], Uthman
  /// [23-35], Ali [35-40], Umar ibn Abd al-Aziz [99-101] (hijri).
  static const _years = {
    'abubakr': (11, 13),
    'umar': (13, 23),
    'uthman': (23, 35),
    'ali': (35, 40),
    'umar2': (99, 101),
  };

  Widget _timeline(
    AppLocalizations l,
    AppColors c,
    TextTheme t,
    StoriesBook b,
  ) {
    return Padding(
      key: const Key('caliphs-timeline'),
      padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.s),
      child: CreamCard(
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.caliphsTimelineTitle, style: t.titleSmall),
            const SizedBox(height: Space.s),
            for (final ch in b.chapters)
              if (_years[ch.id] case (final from, final to))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: c.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: Space.m),
                      Expanded(child: Text(ch.title, style: t.bodyMedium)),
                      const SizedBox(width: Space.s),
                      Text(
                        l.caliphsTimelineYears(from, to),
                        style: t.labelMedium!.copyWith(color: c.accentText),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: Space.xs),
            Text(l.caliphsTimelineSource, style: t.bodySmall),
          ],
        ),
      ),
    );
  }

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
      child: ClipRRect(
        key: const Key('story-featured'),
        borderRadius: BorderRadius.circular(Radii.card),
        child: ColoredBox(
          color: c.panel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  ExcludeSemantics(
                    child: Image.asset(
                      _art(widget.kind, ch, i),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  PositionedDirectional(
                    start: Space.m,
                    top: Space.m,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.m,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: BorderRadius.circular(Radii.field),
                      ),
                      child: Text(
                        started ? l.storiesNextUp : l.storiesStartHere,
                        style: t.labelMedium!.copyWith(color: c.ink),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(Space.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
            ],
          ),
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
                  _art(widget.kind, ch, i),
                  width: 88,
                  height: 58,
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
    this.index = 0,
    this.arabic,
    this.narrator,
  });

  /// Reads the chapter aloud; the device's voice unless a test gives another.
  final Narrator? narrator;
  final StoryKind kind;
  final StoriesBook book;
  final StoryChapter chapter;
  final String image;

  /// Position of [chapter] in [book]; used for "Chapter 2 of 4" and the
  /// previous and next buttons.
  final int index;

  /// The Arabic edition of the same book, when the app has one.
  final StoriesBook? arabic;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  StoriesProgress? _progress;
  final _ctrl = ScrollController();
  double _read = 0;
  double _scale = 1.0;
  bool _ar = false;
  bool _listening = false;
  Narrator? _narrator;

  StoryChapter? get _arChapter => widget.arabic?.chapters
      .where((c) => c.id == widget.chapter.id)
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    StoriesProgress.load().then((p) {
      if (mounted) setState(() => _progress = p);
    });
    _ctrl.addListener(() {
      if (!_ctrl.hasClients || _ctrl.position.maxScrollExtent <= 0) return;
      final v = (_ctrl.offset / _ctrl.position.maxScrollExtent).clamp(0.0, 1.0);
      if ((v - _read).abs() > 0.01) setState(() => _read = v);
    });
  }

  Future<void> _toggleListen(StoryChapter ch, bool ar) async {
    final l = AppLocalizations.of(context);
    final n = _narrator ??= widget.narrator ?? DeviceNarrator();
    if (_listening) {
      await n.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() => _listening = true);
    final ok = await n.speak([
      for (final b in ch.blocks) b.text,
    ], ar ? 'ar' : 'en-US');
    if (!mounted) return;
    setState(() => _listening = false);
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.storiesNoVoice)));
    }
  }

  @override
  void dispose() {
    _narrator?.stop();
    _ctrl.dispose();
    super.dispose();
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

  void _go(int to) {
    final ch = widget.book.chapters[to];
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => StoryReaderScreen(
          book: widget.book,
          chapter: ch,
          kind: widget.kind,
          index: to,
          arabic: widget.arabic,
          image: widget.image,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = _ar && _arChapter != null;
    final ch = ar ? _arChapter! : widget.chapter;
    final book = ar ? widget.arabic! : widget.book;
    final blocks = _rows(ch);
    final isRead = _progress?.read.contains(widget.chapter.id) ?? false;
    final total = widget.book.chapters.length;
    final art = storyArt(widget.kind.name, widget.chapter.id, widget.index);
    final pre = <Widget>[
      PageHeader(title: ch.title, back: true, image: widget.image),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.card),
          child: ExcludeSemantics(
            child: Image.asset(
              art,
              height: 170,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, 0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonalIcon(
            key: const Key('story-listen'),
            onPressed: () => _toggleListen(ch, ar),
            icon: Icon(
              _listening ? Icons.stop_circle_outlined : Icons.headphones,
            ),
            label: Text(_listening ? l.storiesStopListening : l.storiesListen),
          ),
        ),
      ),
      if (_arChapter != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, 0),
          child: Wrap(
            spacing: Space.s,
            children: [
              ChoiceChip(
                key: const Key('story-lang-en'),
                label: const Text('English'),
                selected: !_ar,
                onSelected: (_) => setState(() => _ar = false),
              ),
              ChoiceChip(
                key: const Key('story-lang-ar'),
                label: const Text('العربية'),
                selected: _ar,
                onSelected: (_) => setState(() => _ar = true),
              ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.m),
        child: CreamCard(
          padding: const EdgeInsets.all(Space.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.storiesSourceTitle, style: t.titleSmall),
              const SizedBox(height: Space.xs),
              Text(
                l.storiesSourceLine(book.title, book.author, book.edition),
                textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
                style: t.bodySmall,
              ),
              const SizedBox(height: Space.s),
              Text(_classNote(l), style: t.bodySmall),
              if (!ar && widget.arabic == null) ...[
                const SizedBox(height: Space.s),
                Text(l.storiesEnglishOnly, style: t.bodySmall),
              ],
            ],
          ),
        ),
      ),
      if (widget.chapter.prophetId != null)
        HairlineRow(
          leading: Icon(Icons.format_quote, color: c.primary),
          title: l.storiesHadithRow(widget.chapter.title),
          subtitle: widget.kind.companions
              ? l.sahabaHadithRowNote
              : l.storiesHadithRowNote,
          onTap: _openHadith,
        ),
    ];
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _ctrl,
              padding: const EdgeInsets.only(bottom: Space.l),
              itemCount: pre.length + blocks.length + 1,
              itemBuilder: (context, i) {
                if (i < pre.length) return pre[i];
                if (i == pre.length + blocks.length) {
                  return Padding(
                    padding: const EdgeInsets.all(Space.page),
                    child: FilledButton.tonalIcon(
                      key: const Key('story-read'),
                      onPressed: () async {
                        final p = _progress ?? await StoriesProgress.load();
                        await p.toggle(widget.chapter.id);
                        if (mounted) setState(() => _progress = p);
                      },
                      icon: Icon(
                        isRead ? Icons.check_circle : Icons.circle_outlined,
                      ),
                      label: Text(
                        isRead ? l.storiesMarkedRead : l.storiesMarkRead,
                      ),
                    ),
                  );
                }
                final row = blocks[i - pre.length];
                if (row.verse != null) {
                  return _verseCard(context, row.verse!, c, t);
                }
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
                final base = ar
                    ? TextStyle(
                        fontFamily: AppType.arabicDisplay,
                        fontSize: (b.isHeading ? 24 : 21) * _scale,
                        height: 1.9,
                        fontWeight: b.isHeading
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: c.ink,
                      )
                    : (b.isHeading
                          ? t.titleMedium!.copyWith(
                              fontSize: t.titleMedium!.fontSize! * _scale,
                            )
                          : t.bodyLarge!.copyWith(
                              height: 1.65,
                              fontSize: t.bodyLarge!.fontSize! * _scale,
                            ));
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    Space.page,
                    b.isHeading ? Space.l : 0,
                    Space.page,
                    b.isHeading ? Space.xs : Space.s,
                  ),
                  child: Text(
                    b.text,
                    textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
                    style: base,
                  ),
                );
              },
            ),
          ),
          _bar(context, l, c, t, total),
        ],
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    TextTheme t,
    int total,
  ) {
    final pct = (_read * 100).round();
    return Material(
      color: c.surface,
      elevation: 6,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              key: const Key('story-progress'),
              value: _read,
              minHeight: 3,
              color: c.primary,
              backgroundColor: c.line,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s,
                vertical: 2,
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('story-prev'),
                    tooltip: l.storiesPrev,
                    onPressed: widget.index > 0
                        ? () => _go(widget.index - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      l.storiesChapterOf(widget.index + 1, total, pct),
                      textAlign: TextAlign.center,
                      style: t.labelMedium,
                    ),
                  ),
                  IconButton(
                    key: const Key('story-smaller'),
                    tooltip: l.storiesSmaller,
                    onPressed: () =>
                        setState(() => _scale = (_scale - 0.1).clamp(0.8, 1.6)),
                    icon: const Icon(Icons.text_decrease),
                  ),
                  IconButton(
                    key: const Key('story-larger'),
                    tooltip: l.storiesLarger,
                    onPressed: () =>
                        setState(() => _scale = (_scale + 0.1).clamp(0.8, 1.6)),
                    icon: const Icon(Icons.text_increase),
                  ),
                  IconButton(
                    key: const Key('story-next'),
                    tooltip: l.storiesNext,
                    onPressed: widget.index < total - 1
                        ? () => _go(widget.index + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          ],
        ),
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
                fontSize: 22 * _scale,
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
