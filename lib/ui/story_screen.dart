import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/paper.dart';
import '../core/design/theme.dart';
import '../features/quran/translation_importer.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// One passage of a story: a verse range of one surah.
class StoryPassage {
  const StoryPassage(this.from, this.to);
  final int from, to;
}

/// Layout study for the story reader. It uses ONLY the Quran text and an
/// attributed translation; titles are placeholders and say so, and no
/// history, dialogue or imagery is added. Real story content will use the
/// same layout once its sources are cleared and reviewed.
const _studySurah = 12;
const _studyPassages = [
  StoryPassage(1, 3),
  StoryPassage(4, 6),
  StoryPassage(7, 10),
];

class StoryScreen extends StatefulWidget {
  const StoryScreen({
    super.key,
    required this.services,
    this.initialOffset = 0,
  });
  final AppServices services;
  final double initialOffset;

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  late final _scroll = ScrollController(
    initialScrollOffset: widget.initialOffset,
  );
  final _progress = ValueNotifier<double>(0);
  Translation? _translation;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.hasClients && _scroll.position.maxScrollExtent > 0) {
        _progress.value = (_scroll.offset / _scroll.position.maxScrollExtent)
            .clamp(0.0, 1.0);
      }
    });
    final id =
        widget.services.settings.value.translationIds.firstOrNull ?? 'en.sahih';
    widget.services.translation(id).then((t) {
      if (mounted) setState(() => _translation = t);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  String _chapterTitle(AppLocalizations l, int i) =>
      [l.storyCh1, l.storyCh2, l.storyCh3][i];

  int _minutes() {
    final t = _translation;
    if (t == null) return 1;
    var words = 0;
    for (final p in _studyPassages) {
      for (var v = p.from; v <= p.to; v++) {
        words += t.verses['$_studySurah:$v']!.split(RegExp(r'\s+')).length;
      }
    }
    return math.max(1, (words / 190).ceil());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final svc = widget.services;
    final surah = svc.surahs[_studySurah - 1];
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: c.onPanel,
        iconTheme: IconThemeData(color: c.onPanel),
      ),
      body: Stack(
        children: [
          ListView(
            controller: _scroll,
            padding: EdgeInsets.zero,
            children: [
              _cover(context, l, c, type, surah.arabicName),
              for (var i = 0; i < _studyPassages.length; i++)
                _passage(context, l, c, type, i, _studyPassages[i], surah.ayat),
              const SizedBox(height: Space.huge),
            ],
          ),
          // Reading position: a fine vertical rule on the trailing edge.
          PositionedDirectional(
            end: 6,
            top: 120,
            bottom: 60,
            child: ExcludeSemantics(
              child: ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (_, v, _) => SizedBox(
                  width: 2,
                  child: Column(
                    children: [
                      Expanded(
                        flex: (v * 1000).round() + 1,
                        child: Container(color: c.primary),
                      ),
                      Expanded(
                        flex: ((1 - v) * 1000).round() + 1,
                        child: Container(color: c.line),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cover(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
    String arabic,
  ) {
    return Container(
      color: c.panel,
      height: 460,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: Image.asset(
                'assets/images/scenes/desert_city_dusk.webp',
                fit: BoxFit.cover,
                alignment: const Alignment(0, 0.3),
              ),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(
              color: const Color(0xFF10231A).withValues(alpha: 0.72),
            ),
          ),
          PositionedDirectional(
            start: -10,
            bottom: -64,
            child: ExcludeSemantics(
              child: Text(
                arabic,
                style: TextStyle(
                  fontFamily: AppType.quran,
                  fontSize: 190,
                  height: 1.4,
                  color: c.onPanel.withValues(alpha: 0.13),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              0,
              Space.page,
              Space.xxl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.storyStudyRow,
                  style: type.editorialTitle(c, color: c.onPanel, size: 52),
                ),
                const SizedBox(height: Space.s),
                Text(
                  l.storyCoverDeck,
                  style: type.editorialDeck(c, color: c.onPanelQuiet),
                ),
                const SizedBox(height: Space.xl),
                Text(
                  '${l.storyPassages(_studyPassages.length)}, ${l.storyReading(_minutes())}',
                  style: type.metadata(c, color: c.onPanelQuiet),
                ),
                const SizedBox(height: Space.m),
                Text(
                  l.storyPlaceholderNote,
                  style: type.margin(c, color: c.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _passage(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
    int index,
    StoryPassage p,
    int total,
  ) {
    final svc = widget.services;
    final t = _translation;
    final tl = t?.meta.id.split('.').first ?? 'en';
    final verses = [
      for (var v = p.from; v <= p.to; v++)
        svc.quran.firstWhere((a) => a.surah == _studySurah && a.ayah == v),
    ];
    // Pull quote: the first verse of the middle passage, in large italic.
    final pull = index == 1 && t != null
        ? t.verses['$_studySurah:${p.from}']!
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.huge, Space.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.storyPassageLabel(index + 1), style: type.margin(c)),
          const SizedBox(height: Space.s),
          Text(
            _chapterTitle(l, index),
            style: type.editorialTitle(c, size: 36),
          ),
          const SizedBox(height: Space.s),
          Text(l.storyVerses(p.from, p.to), style: type.metadata(c)),
          const SizedBox(height: Space.l),
          Container(height: 1, color: c.line),
          const SizedBox(height: Space.xl),
          for (final a in verses)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 30,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${a.ayah}',
                        style: type.metadata(c, color: c.accentText),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          a.text,
                          textDirection: TextDirection.rtl,
                          style: type.quranText(c, 0.95),
                        ),
                        if (t != null)
                          Padding(
                            padding: const EdgeInsets.only(top: Space.s),
                            child: Directionality(
                              textDirection: isRtlLanguage(tl)
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              child: Text(
                                t.verses['${a.surah}:${a.ayah}']!,
                                style: isRtlLanguage(tl)
                                    ? type.reading(c, lang: tl)
                                    : type.readingLong(c),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (pull != null) ...[
            const SizedBox(height: Space.m),
            Container(
              padding: const EdgeInsetsDirectional.only(start: Space.l),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: c.accent, width: 2),
                ),
              ),
              child: Text(
                pull,
                style: TextStyle(
                  fontFamily: AppType.serif,
                  fontStyle: FontStyle.italic,
                  fontSize: 24,
                  height: 1.4,
                  color: c.primary,
                ),
              ),
            ),
            const SizedBox(height: Space.xl),
          ],
          Text(l.storyWhere, style: type.margin(c)),
          const SizedBox(height: Space.s),
          _PassageMap(
            total: total,
            from: p.from,
            to: p.to,
            ink: c.primary,
            faint: c.line,
          ),
          const SizedBox(height: Space.xl),
          InsetSurface(
            padding: const EdgeInsets.all(Space.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.storySources, style: type.margin(c, color: c.ink)),
                const SizedBox(height: Space.xs),
                Text(
                  l.storySourcesBody(
                    _studySurah,
                    p.from,
                    p.to,
                    t == null ? '' : isolate(t.meta.name.trim()),
                  ),
                  style: type.margin(c),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A diagram built from real data: every ayah of the surah as a fine tick,
/// the passage highlighted. Shows at a glance how much of the surah it covers.
class _PassageMap extends StatelessWidget {
  const _PassageMap({
    required this.total,
    required this.from,
    required this.to,
    required this.ink,
    required this.faint,
  });
  final int total, from, to;
  final Color ink, faint;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$from to $to of $total',
      child: SizedBox(
        height: 22,
        width: double.infinity,
        child: CustomPaint(
          painter: _PassageMapPainter(total, from, to, ink, faint),
        ),
      ),
    );
  }
}

class _PassageMapPainter extends CustomPainter {
  _PassageMapPainter(this.total, this.from, this.to, this.ink, this.faint);
  final int total, from, to;
  final Color ink, faint;

  @override
  void paint(Canvas canvas, Size s) {
    final step = s.width / total;
    for (var i = 1; i <= total; i++) {
      final inside = i >= from && i <= to;
      canvas.drawLine(
        Offset((i - 0.5) * step, inside ? 0 : 6),
        Offset((i - 0.5) * step, s.height),
        Paint()
          ..strokeWidth = math.max(1, step * 0.55)
          ..color = inside ? ink : faint,
      );
    }
  }

  @override
  bool shouldRepaint(_PassageMapPainter o) =>
      o.total != total || o.from != from || o.to != to;
}
