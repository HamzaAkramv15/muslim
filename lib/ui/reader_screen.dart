import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../data/app_database.dart';
import '../features/links/verse_links.dart';
import '../features/notes/notes_repo.dart';
import '../features/audio/reciters.dart';
import '../features/quran/quran_importer.dart';
import '../features/quran/surah_info.dart';
import '../features/quran/translation_importer.dart';
import '../features/settings/settings.dart';
import '../l10n/app_localizations.dart';
import 'ayah_player.dart';
import 'labels.dart';
import 'reciter_picker.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;
import 'study_sheet.dart';

const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
String _arabicDigits(int n) =>
    n.toString().split('').map((d) => _arabicIndic[int.parse(d)]).join();

/// Quran reader. The Arabic is the unmodified Tanzil text, set like a Mushaf
/// page: open text with end-of-ayah markers, no permanent buttons. Tap an
/// ayah for its actions. Translations are separate blocks, each with its
/// translator.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.services,
    required this.surah,
    this.initialAyah = 1,
    this.player,
  });
  final AppServices services;
  final int surah;
  final int initialAyah;

  /// Injected in tests; null creates the real just_audio player lazily.
  final AyahPlayer? player;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final List<Ayah> _ayat = widget.services.quran
      .where((a) => a.surah == widget.surah)
      .toList();
  final _translations = <Translation>[];
  Set<String> _bookmarked = {};
  List<VerseLink> _links = const [];
  late final AyahPlayer _player = widget.player ?? createAyahPlayer();
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  final _progress = ValueNotifier<double>(0);
  int? _selected;
  bool _error = false;

  /// False while the page is still sliding in: the long list of verses (big
  /// Arabic text, translations) is built only after the slide has finished, so
  /// the slide itself stays smooth. Only the header plate shows meanwhile.
  bool _ready = false;
  Animation<double>? _routeAnim;
  Timer? _rememberTimer;

  @override
  void initState() {
    super.initState();
    _useCachedTranslations();
    _load();
    VerseLinks.load(rootBundle).then((v) {
      if (mounted) setState(() => _links = v);
    }, onError: (_) {});
    _player.addListener(_changed);
    // Get the player and the verse timings ready now, so tapping play is instant.
    _player.prepare(
      reciter: _reciter,
      surah: widget.surah,
      downloader: widget.services.downloader,
    );
    // Reading progress follows the first visible item.
    _positions.itemPositions.addListener(() {
      final pos = _positions.itemPositions.value;
      if (pos.isEmpty || _ayat.isEmpty) return;
      final first = pos.map((p) => p.index).reduce((a, b) => a < b ? a : b);
      _progress.value = (first / (_ayat.length + 1)).clamp(0.0, 1.0);
    });
    // Show which verse we jumped to, then let the highlight fade away.
    if (widget.initialAyah > 1) {
      _selected = widget.initialAyah;
      Future<void>.delayed(const Duration(milliseconds: 2800), () {
        if (mounted && _selected == widget.initialAyah) {
          setState(() => _selected = null);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready || _routeAnim != null) return;
    final anim = ModalRoute.of(context)?.animation;
    if (anim == null || anim.isCompleted) {
      _ready = true;
    } else {
      _routeAnim = anim..addStatusListener(_routeStatus);
    }
  }

  void _routeStatus(AnimationStatus st) {
    if (st == AnimationStatus.completed && mounted) {
      _routeAnim?.removeStatusListener(_routeStatus);
      setState(() => _ready = true);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _useCachedTranslations() {
    final ids = widget.services.settings.value.translationIds;
    final have = [for (final id in ids) widget.services.cachedTranslation(id)];
    if (have.every((t) => t != null)) {
      _translations.addAll(have.whereType<Translation>());
    }
  }

  Future<void> _load() async {
    try {
      final ids = widget.services.settings.value.translationIds;
      final loaded = <Translation>[];
      for (final id in ids) {
        loaded.add(await widget.services.translation(id));
      }
      final db = widget.services.db;
      final rows = await db.select(db.bookmarks).get();
      if (!mounted) return;
      setState(() {
        _translations
          ..clear()
          ..addAll(loaded);
        _bookmarked = rows.map((r) => r.itemId).toSet();
      });
      // Saving the place rebuilds listeners; do it once the page has settled.
      _rememberTimer = Timer(const Duration(milliseconds: 500), () {
        if (mounted) _remember(widget.initialAyah);
      });
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  Future<void> _remember(int ayah) {
    final st = widget.services.settings;
    return st.update(
      st.value.copyWith(lastReadSurah: widget.surah, lastReadAyah: ayah),
    );
  }

  String _id(Ayah a) => 'quran:${a.surah}:${a.ayah}';

  Future<void> _toggleBookmark(Ayah a) async {
    final db = widget.services.db;
    final id = _id(a);
    if (_bookmarked.contains(id)) {
      await (db.delete(db.bookmarks)..where((b) => b.itemId.equals(id))).go();
      setState(() => _bookmarked.remove(id));
    } else {
      await db
          .into(db.bookmarks)
          .insert(
            BookmarksCompanion.insert(
              itemId: id,
              createdAt: widget.services.now(),
            ),
          );
      setState(() => _bookmarked.add(id));
    }
    HapticFeedback.selectionClick();
  }

  Future<void> _addNote(AppLocalizations l, Ayah a) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 8,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(hintText: l.noteHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.noteCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(l.noteSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null) return;
    await NotesRepo(widget.services.db)
        .add(_id(a), text, widget.services.now());
  }

  /// The stop sign: one marker, moved here or removed if it is already here.
  void _toggleStop(AppLocalizations l, Ayah a) {
    final st = widget.services.settings;
    final here = st.value.stop == (a.surah, a.ayah);
    st.update(
      here ? st.value.withStop(null, null) : st.value.withStop(a.surah, a.ayah),
    );
    HapticFeedback.selectionClick();
    if (!here) {
      final info = widget.services.surahs[a.surah - 1];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.stopMarkDone(verseRef(context, info, a.ayah))),
        ),
      );
    }
  }

  /// The reciter chosen in Settings. Never changed by a fallback pick.
  Reciter get _defaultReciter {
    final id = widget.services.settings.value.reciterId;
    return allReciters.firstWhere(
      (r) => r.id == id,
      orElse: () => reciters.first,
    );
  }

  /// A stand-in picked while reading this surah because the default has no
  /// recording of it. It lives only as long as this page.
  Reciter? _standIn;

  Reciter get _reciter =>
      !_defaultReciter.hasSurah(widget.surah) && _standIn != null
      ? _standIn!
      : _defaultReciter;

  @override
  void dispose() {
    _player.removeListener(_changed);
    if (widget.player == null) _player.dispose();
    _rememberTimer?.cancel();
    _routeAnim?.removeStatusListener(_routeStatus);
    _progress.dispose();
    super.dispose();
  }

  Future<void> _showActions(Ayah a) async {
    setState(() => _selected = a.ayah);
    final l = AppLocalizations.of(context);
    final info = widget.services.surahs[widget.surah - 1];
    await showAppSheet<void>(
      context,
      builder: (ctx) {
        final playing = _player.playing && _player.currentAyah == a.ayah;
        final marked = _bookmarked.contains(_id(a));
        final c = ctx.colors;
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.s,
                    Space.page,
                    Space.m,
                  ),
                  child: Text(
                    verseRef(ctx, info, a.ayah),
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
                if (playing)
                  HairlineRow(
                    title: l.stopAudio,
                    leading: Icon(Icons.stop_circle_outlined, color: c.primary),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _togglePlay(l, a);
                    },
                  )
                else ...[
                  // Ask what to play: just this verse, or from here to the end.
                  if (_player.canPlayOnlyThis(_reciter))
                    HairlineRow(
                      title: l.audioOnlyThisVerse,
                      leading: Icon(
                        Icons.play_circle_outline,
                        color: c.primary,
                      ),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _togglePlay(l, a, onlyThis: true);
                      },
                    ),
                  HairlineRow(
                    title: _player.canPlayOnlyThis(_reciter)
                        ? l.audioFromThisVerse
                        : l.audioPlaySurah,
                    leading: Icon(Icons.playlist_play, color: c.primary),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _togglePlay(l, a);
                    },
                  ),
                  // To the end of the juz (it can end in this surah or in a later one).
                  if (_player.canPlayOnlyThis(_reciter))
                    HairlineRow(
                      title: l.audioToEndOfJuz(
                        juzOf(widget.services.juzs, a.surah, a.ayah),
                      ),
                      leading: Icon(Icons.queue_music, color: c.primary),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _togglePlay(l, a, untilJuzEnd: true);
                      },
                    ),
                ],
                HairlineRow(
                  title: marked ? l.bookmarkRemove : l.bookmarkAdd,
                  leading: Icon(
                    marked ? Icons.bookmark : Icons.bookmark_border,
                    color: c.primary,
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _toggleBookmark(a);
                  },
                ),
                for (final link in visibleLinksFor(_links, a.surah, a.ayah))
                  HairlineRow(
                    title: l.linkedHadith,
                    subtitle:
                        '${contentIsArabic(context) ? link.hadith.bookNameAr : link.hadith.bookName}, ${link.hadith.number}',
                    leading: Icon(Icons.format_quote, color: c.primary),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      showAppSheet<void>(
                        context,
                        builder: (_) => SafeArea(
                          child: SingleChildScrollView(
                            child: GuideHadithCard(link.hadith),
                          ),
                        ),
                      );
                    },
                  ),
                HairlineRow(
                  title: l.noteAdd,
                  leading: Icon(Icons.edit_note, color: c.primary),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _addNote(l, a);
                  },
                ),
                HairlineRow(
                  title:
                      widget.services.settings.value.stop == (a.surah, a.ayah)
                      ? l.stopMarkRemove
                      : l.stopMarkSet,
                  leading: Icon(Icons.front_hand_outlined, color: c.primary),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _toggleStop(l, a);
                  },
                ),
                HairlineRow(
                  title: l.studyAction,
                  leading: Icon(Icons.auto_stories_outlined, color: c.primary),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    showStudy(context, widget.services, a);
                  },
                ),
                HairlineRow(
                  title: l.actionCopyRef,
                  leading: Icon(Icons.copy, color: c.primary),
                  last: true,
                  onTap: () async {
                    final ref = '${a.surah}:${a.ayah}';
                    Navigator.of(ctx).pop();
                    await Clipboard.setData(ClipboardData(text: ref));
                    if (mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(l.copiedRef(ref))));
                    }
                  },
                ),
                const SizedBox(height: Space.l),
              ],
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _selected = null);
  }

  Future<void> _showReadingSheet() async {
    final l = AppLocalizations.of(context);
    await showAppSheet<void>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final s = widget.services.settings.value;
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.s,
              Space.page,
              Space.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.readerSettings,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: Space.l),
                Text(
                  l.textSizeSetting,
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                Slider(
                  min: 0.8,
                  max: 1.6,
                  divisions: 8,
                  value: s.arabicFontScale,
                  onChanged: (v) async {
                    await widget.services.settings.update(
                      s.copyWith(arabicFontScale: v),
                    );
                    setSheet(() {});
                    if (mounted) setState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.showTranslations),
                  value: s.showTranslations,
                  onChanged: (v) async {
                    await widget.services.settings.update(
                      s.copyWith(showTranslations: v),
                    );
                    setSheet(() {});
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final info = widget.services.surahs[widget.surah - 1];
    final s = widget.services.settings.value;
    final basmala = widget.services.basmala;
    // The recitation can run past this surah (end of juz): only highlight here.
    final playingAyah = _player.playing && _player.currentSurah == widget.surah
        ? _player.currentAyah
        : null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        scrolledUnderElevation: 3,
        shadowColor: c.shadow.withValues(alpha: 0.25),
        shape: const Border(),
        title: Text(surahLabel(context, info)),
        actions: [
          IconButton(
            tooltip: l.readerSettings,
            icon: const Icon(Icons.text_fields),
            onPressed: _showReadingSheet,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (_, v, _) => LinearProgressIndicator(
              // Moving bar while the recitation is being fetched.
              value: _player.loading ? null : v,
              minHeight: 2,
              color: _player.loading ? c.accent : c.primary,
              backgroundColor: c.line,
            ),
          ),
        ),
      ),
      body: _error
          ? Center(child: Text(l.dataError))
          : !_ready
          ? ListView(
              physics: const NeverScrollableScrollPhysics(),
              children: [_header(context, info, basmala, s.arabicFontScale, l)],
            )
          : ScrollablePositionedList.builder(
              itemScrollController: _scroll,
              itemPositionsListener: _positions,
              // Item 0 is the surah header, item N is ayah N: the jump lands
              // exactly on the chosen verse whatever the verse heights are.
              initialScrollIndex:
                  widget.initialAyah > 1 && widget.initialAyah <= _ayat.length
                  ? widget.initialAyah
                  : 0,
              padding: const EdgeInsets.only(bottom: Space.huge),
              itemCount: _ayat.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return _header(context, info, basmala, s.arabicFontScale, l);
                }
                if (i == _ayat.length + 1) return _notice(context, l);
                final a = _ayat[i - 1];
                return _ayahBlock(
                  context,
                  a,
                  basmala,
                  s,
                  playingAyah == a.ayah,
                );
              },
            ),
      bottomNavigationBar: _player.playing ? _nowPlaying(context, l) : null,
    );
  }

  Widget _nowPlaying(BuildContext context, AppLocalizations l) {
    final c = context.colors;
    return Material(
      color: c.panel,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.page,
            vertical: Space.s,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.nowPlaying(_reciter.englishName),
                  style: Theme.of(context).textTheme.labelLarge!
                      .copyWith(color: c.onPanel),
                ),
              ),
              IconButton(
                tooltip: l.stopAudio,
                icon: Icon(Icons.stop_circle_outlined, color: c.onPanel),
                onPressed: _player.stop,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Surah title block: Arabic name, transliteration and meaning, then the
  /// basmala when it is not itself ayah 1 (surahs 2 to 8 and 10 to 114).
  Widget _header(
    BuildContext context,
    SurahInfo info,
    String basmala,
    double scale,
    AppLocalizations l,
  ) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final first = splitBasmala(_ayat.first, basmala);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.l),
      child: Column(
        children: [
          SurahCartouche(
            onTap: () => _askPlaySurah(AppLocalizations.of(context), info),
            child: Column(
              children: [
                Text(
                  info.arabicName,
                  style: TextStyle(
                    fontFamily: AppType.quran,
                    fontSize: 44,
                    height: 1.8,
                    color: c.primary,
                  ),
                ),
                Text(info.transliteration, style: t.headlineMedium),
                const SizedBox(height: Space.xs),
                Text(
                  contentIsArabic(context)
                      ? '${l.ayatCount(info.ayat)}، ${info.meccan ? l.meccan : l.medinan}'
                      : '${info.englishName}, ${l.ayatCount(info.ayat)}, ${info.meccan ? l.meccan : l.medinan}',
                  textAlign: TextAlign.center,
                  style: t.labelMedium,
                ),
              ],
            ),
          ),
          if (first.basmala != null) ...[
            const SizedBox(height: Space.xl),
            Text(
              first.basmala!,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppType.quran,
                fontSize: 30 * scale,
                height: 2.0,
                color: c.accentText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _ayahBlock(
    BuildContext context,
    Ayah a,
    String basmala,
    Settings s,
    bool playing,
  ) {
    final c = context.colors;
    return Column(
      children: [
        _ayahBody(context, a, basmala, s, playing),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: Divider(height: 1, color: c.line),
        ),
      ],
    );
  }

  Widget _ayahBody(
    BuildContext context,
    Ayah a,
    String basmala,
    Settings s,
    bool playing,
  ) {
    final c = context.colors;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final parts = splitBasmala(a, basmala);
    final selected = _selected == a.ayah || playing;
    return Semantics(
      container: true,
      label: '${a.surah}:${a.ayah}',
      child: InkWell(
        onTap: () => _showActions(a),
        child: AnimatedContainer(
          duration: motion(context, Motion.quick),
          color: selected ? c.mist : Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: Space.page,
            vertical: Space.m,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (s.stop == (a.surah, a.ayah))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StopSignBanner(
                    label: AppLocalizations.of(context).stopMarkRowTitle,
                  ),
                ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: parts.rest),
                    TextSpan(
                      text: ' ﴿${_arabicDigits(a.ayah)}﴾',
                      style: TextStyle(
                        color: c.accentText,
                        fontSize: 26 * s.arabicFontScale,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: type.quranText(c, s.arabicFontScale),
              ),
              if (s.showTranslations)
                for (final t in _translations) _translationBlock(context, t, a),
              if (_bookmarked.contains(_id(a)))
                Padding(
                  padding: const EdgeInsets.only(top: Space.s),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Icon(Icons.bookmark, size: 18, color: c.accentText),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _translationBlock(BuildContext context, Translation t, Ayah a) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final code = t.meta.id.split('.').first;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final name = t.meta.name.trim();
    final translator = t.meta.translator.trim();
    return Padding(
      padding: const EdgeInsets.only(top: Space.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: isRtlLanguage(code)
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: Text(
              t.verses['${a.surah}:${a.ayah}']!,
              style: type.reading(c, lang: code),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name == translator
                ? l.translationLabel(isolate(name))
                : l.translatorBy(isolate(name), isolate(translator)),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }

  Widget _notice(BuildContext context, AppLocalizations l) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.page,
        Space.xl,
        Space.page,
        Space.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.quranTextCredit, style: style),
          if (!_reciter.followsAyah) ...[
            const SizedBox(height: 6),
            Text(l.audioSurahOnly, style: style),
          ],
        ],
      ),
    );
  }

  /// The chosen reciter has no recording of this surah: say so and offer
  /// working alternatives (same reciter's other recordings first).
  Future<void> _suggestReciters(AppLocalizations l, Ayah a) async {
    final picked = await askAlternativeReciter(
      context,
      _defaultReciter,
      a.surah,
    );
    if (picked == null || !mounted) return;
    setState(() => _standIn = picked);
    await _togglePlay(l, a);
  }

  /// Tapping the surah title: offer to listen to the whole surah from its start.
  Future<void> _askPlaySurah(AppLocalizations l, SurahInfo info) async {
    final yes = await showAppSheet<bool>(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                Space.s,
                Space.page,
                Space.m,
              ),
              child: Text(
                l.audioWholeSurahAsk(surahLabel(ctx, info)),
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
            ),
            HairlineRow(
              title: l.audioFromStart,
              leading: Icon(
                Icons.play_circle_outline,
                color: ctx.colors.primary,
              ),
              onTap: () => Navigator.of(ctx).pop(true),
            ),
            HairlineRow(
              title: l.cancel,
              leading: Icon(Icons.close, color: ctx.colors.quiet),
              onTap: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ),
    );
    if (yes != true || !mounted) return;
    final first = _ayat.first;
    if (_player.playing) await _player.stop();
    await _togglePlay(l, first);
  }

  Future<void> _togglePlay(
    AppLocalizations l,
    Ayah a, {
    bool onlyThis = false,
    bool untilJuzEnd = false,
  }) async {
    if (!_player.supported) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.audioUnsupported)));
      return;
    }
    if (_player.playing &&
        _player.currentSurah == a.surah &&
        _player.currentAyah == a.ayah) {
      await _player.stop();
      return;
    }
    if (!_reciter.hasSurah(a.surah)) {
      await _suggestReciters(l, a);
      return;
    }
    final end = untilJuzEnd
        ? juzEndOf(
            widget.services.juzs,
            widget.services.counts,
            a.surah,
            a.ayah,
          )
        : null;
    // Start the sound first; saving the reading place can wait.
    final started = _player.playFrom(
      reciter: _reciter,
      counts: widget.services.counts,
      surah: a.surah,
      ayah: a.ayah,
      downloader: widget.services.downloader,
      onlyThis: onlyThis,
      endSurah: end?.$1,
      endAyah: end?.$2,
    );
    unawaited(_remember(a.ayah));
    await started;
  }
}
