import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../data/app_database.dart';
import '../features/audio/reciters.dart';
import '../features/quran/quran_importer.dart';
import '../features/quran/surah_info.dart';
import '../features/quran/translation_importer.dart';
import '../l10n/app_localizations.dart';
import 'ayah_player.dart';
import 'labels.dart';
import 'reciter_picker.dart';
import 'study_sheet.dart';

sealed class _Item {}

class _Header extends _Item {
  _Header(this.surah);
  final int surah;
}

class _Verse extends _Item {
  _Verse(this.ayah);
  final Ayah ayah;
}

class _End extends _Item {}

/// The whole Quran as one endless page: every surah follows the last, with no
/// need to go back and pick the next one. Remembers where you stopped.
class FullQuranScreen extends StatefulWidget {
  const FullQuranScreen({super.key, required this.services, this.startAt});
  final AppServices services;

  /// (surah, ayah) to open at; defaults to where the user last stopped.
  final (int, int)? startAt;

  @override
  State<FullQuranScreen> createState() => _FullQuranScreenState();
}

class _FullQuranScreenState extends State<FullQuranScreen> {
  late final List<_Item> _items;
  final _index = <int, int>{}; // surah*1000+ayah -> list index
  final _headerIndex = <int, int>{};
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  final _current = ValueNotifier<int>(1);
  final _translations = <Translation>[];
  Timer? _save;
  late final AyahPlayer _player = createAyahPlayer();
  final _bookmarked = <String>{};
  (int, int)? _selected;

  /// The reciter chosen in Settings. Never changed by a fallback pick.
  Reciter get _defaultReciter {
    final id = widget.services.settings.value.reciterId;
    return allReciters.firstWhere(
      (r) => r.id == id,
      orElse: () => reciters.first,
    );
  }

  /// Stand-in picked for a surah the default lacks; used only for such
  /// surahs, and only while this page is open.
  Reciter? _standIn;

  Reciter _reciterFor(int surah) =>
      !_defaultReciter.hasSurah(surah) && (_standIn?.hasSurah(surah) ?? false)
      ? _standIn!
      : _defaultReciter;

  Reciter get _reciter => _reciterFor(_current.value);

  String _id(Ayah a) => 'quran:${a.surah}:${a.ayah}';

  @override
  void initState() {
    super.initState();
    final s = widget.services;
    _items = [];
    var bySurah = <int, List<Ayah>>{};
    for (final a in s.quran) {
      (bySurah[a.surah] ??= []).add(a);
    }
    for (var n = 1; n <= 114; n++) {
      _headerIndex[n] = _items.length;
      _items.add(_Header(n));
      for (final a in bySurah[n]!) {
        _index[n * 1000 + a.ayah] = _items.length;
        _items.add(_Verse(a));
      }
    }
    _items.add(_End());
    for (final id in s.settings.value.translationIds) {
      final t = s.cachedTranslation(id);
      if (t != null) {
        _translations.add(t);
      } else {
        s.translation(id).then((t) {
          if (mounted) setState(() => _translations.add(t));
        });
      }
    }
    _positions.itemPositions.addListener(_onScroll);
    _player.addListener(_playerChanged);
    final db = s.db;
    db.select(db.bookmarks).get().then((rows) {
      if (mounted)
        setState(() => _bookmarked.addAll(rows.map((r) => r.itemId)));
    });
  }

  bool _lastPlaying = false;
  int? _lastAyah;
  void _playerChanged() {
    // Redraw only when the playing verse or play state changes, not on every tick.
    final p = _player.playing, a = _player.currentAyah;
    if (p != _lastPlaying || a != _lastAyah || _player.loading) {
      _lastPlaying = p;
      _lastAyah = a;
      if (mounted) setState(() {});
    }
  }

  int get _startIndex {
    final at = widget.startAt ?? widget.services.settings.value.lastRead;
    if (at == null) return 0;
    if (at.$2 <= 1) return _headerIndex[at.$1] ?? 0;
    return _index[at.$1 * 1000 + at.$2] ?? 0;
  }

  void _onScroll() {
    final pos = _positions.itemPositions.value;
    if (pos.isEmpty) return;
    final first = pos
        .where((p) => p.itemTrailingEdge > 0)
        .map((p) => p.index)
        .fold<int>(_items.length, (a, b) => a < b ? a : b);
    final item = _items[first.clamp(0, _items.length - 1)];
    final surah = switch (item) {
      _Header h => h.surah,
      _Verse v => v.ayah.surah,
      _End _ => 114,
    };
    if (_current.value != surah) _current.value = surah;
    if (item is _Verse) {
      _save?.cancel();
      _save = Timer(const Duration(milliseconds: 1500), () {
        final st = widget.services.settings;
        st.update(
          st.value.copyWith(
            lastReadSurah: item.ayah.surah,
            lastReadAyah: item.ayah.ayah,
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _save?.cancel();
    _positions.itemPositions.removeListener(_onScroll);
    _player.removeListener(_playerChanged);
    _player.dispose();
    _current.dispose();
    super.dispose();
  }

  Future<void> _jump() async {
    final l = AppLocalizations.of(context);
    final svc = widget.services;
    final n = await showAppSheet<int>(
      context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          Space.page,
          Space.s,
          Space.page,
          Space.xl,
        ),
        children: [
          Text(l.fullQuranJump, style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: Space.s),
          for (final s in svc.surahs)
            ListTile(
              dense: true,
              title: Text('${s.number}. ${surahLabel(ctx, s)}'),
              onTap: () => Navigator.of(ctx).pop(s.number),
            ),
        ],
      ),
    );
    if (n != null) _scroll.jumpTo(index: _headerIndex[n]!);
  }

  Future<void> _toggleBookmark(Ayah a) async {
    final db = widget.services.db;
    final id = _id(a);
    if (_bookmarked.contains(id)) {
      await (db.delete(db.bookmarks)..where((b) => b.itemId.equals(id))).go();
      if (mounted) setState(() => _bookmarked.remove(id));
    } else {
      await db
          .into(db.bookmarks)
          .insert(
            BookmarksCompanion.insert(
              itemId: id,
              createdAt: widget.services.now(),
            ),
          );
      if (mounted) setState(() => _bookmarked.add(id));
    }
    HapticFeedback.selectionClick();
  }

  Future<void> _play(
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
    if (!_reciterFor(a.surah).hasSurah(a.surah)) {
      final picked = await askAlternativeReciter(
        context,
        _defaultReciter,
        a.surah,
      );
      if (picked == null || !mounted) return;
      setState(() => _standIn = picked);
    }
    await _player.playFrom(
      reciter: _reciterFor(a.surah),
      counts: widget.services.counts,
      surah: a.surah,
      ayah: a.ayah,
      downloader: widget.services.downloader,
      onlyThis: onlyThis,
      endSurah: untilJuzEnd
          ? juzEndOf(
              widget.services.juzs,
              widget.services.counts,
              a.surah,
              a.ayah,
            ).$1
          : null,
      endAyah: untilJuzEnd
          ? juzEndOf(
              widget.services.juzs,
              widget.services.counts,
              a.surah,
              a.ayah,
            ).$2
          : null,
    );
  }

  /// Title tap: offer the whole surah from its start.
  Future<void> _askPlaySurah(AppLocalizations l, int n) async {
    final info = widget.services.surahs[n - 1];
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
    if (_player.playing) await _player.stop();
    final first = widget.services.quran.firstWhere(
      (a) => a.surah == n && a.ayah == 1,
    );
    await _play(l, first);
  }

  void _toggleStop(AppLocalizations l, Ayah a) {
    final st = widget.services.settings;
    final here = st.value.stop == (a.surah, a.ayah);
    st.update(
      here ? st.value.withStop(null, null) : st.value.withStop(a.surah, a.ayah),
    );
    HapticFeedback.selectionClick();
    if (mounted) setState(() {});
    if (!here) {
      final info = widget.services.surahs[a.surah - 1];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.stopMarkDone(verseRef(context, info, a.ayah))),
        ),
      );
    }
  }

  Future<void> _showActions(Ayah a) async {
    setState(() => _selected = (a.surah, a.ayah));
    final l = AppLocalizations.of(context);
    final info = widget.services.surahs[a.surah - 1];
    await showAppSheet<void>(
      context,
      builder: (ctx) {
        final playing =
            _player.playing &&
            _player.currentSurah == a.surah &&
            _player.currentAyah == a.ayah;
        final marked = _bookmarked.contains(_id(a));
        final c = ctx.colors;
        return SafeArea(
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
                    _play(l, a);
                  },
                )
              else ...[
                if (_player.canPlayOnlyThis(_reciter))
                  HairlineRow(
                    title: l.audioOnlyThisVerse,
                    leading: Icon(Icons.play_circle_outline, color: c.primary),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _play(l, a, onlyThis: true);
                    },
                  ),
                HairlineRow(
                  title: _player.canPlayOnlyThis(_reciter)
                      ? l.audioFromThisVerse
                      : l.audioPlaySurah,
                  leading: Icon(Icons.playlist_play, color: c.primary),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _play(l, a);
                  },
                ),
                if (_player.canPlayOnlyThis(_reciter))
                  HairlineRow(
                    title: l.audioToEndOfJuz(
                      juzOf(widget.services.juzs, a.surah, a.ayah),
                    ),
                    leading: Icon(Icons.queue_music, color: c.primary),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _play(l, a, untilJuzEnd: true);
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
              HairlineRow(
                title: widget.services.settings.value.stop == (a.surah, a.ayah)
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

  Widget _nowPlaying(AppLocalizations l) {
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final svc = widget.services;
    final s0 = svc.settings.value;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        scrolledUnderElevation: 3,
        shadowColor: c.shadow.withValues(alpha: 0.25),
        title: ValueListenableBuilder<int>(
          valueListenable: _current,
          builder: (_, n, __) => Text(surahLabel(context, svc.surahs[n - 1])),
        ),
        bottom: _player.loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
        actions: [
          IconButton(
            tooltip: l.readerSettings,
            icon: const Icon(Icons.text_fields),
            onPressed: _showReadingSheet,
          ),
          IconButton(
            tooltip: l.fullQuranJump,
            icon: const Icon(Icons.format_list_numbered),
            onPressed: _jump,
          ),
        ],
      ),
      body: ScrollablePositionedList.builder(
        itemScrollController: _scroll,
        itemPositionsListener: _positions,
        initialScrollIndex: _startIndex,
        itemCount: _items.length,
        padding: const EdgeInsets.only(bottom: Space.huge),
        itemBuilder: (context, i) => switch (_items[i]) {
          _Header h => _header(context, l, h.surah),
          _Verse v => _verse(context, v.ayah, s0.arabicFontScale),
          _End _ => _end(context, l),
        },
      ),
      bottomNavigationBar: _player.playing ? _nowPlaying(l) : null,
    );
  }

  Widget _header(BuildContext context, AppLocalizations l, int n) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final info = widget.services.surahs[n - 1];
    final first = widget.services.quran.firstWhere(
      (a) => a.surah == n && a.ayah == 1,
    );
    final parts = splitBasmala(first, widget.services.basmala);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.xl, Space.l, Space.m),
      child: Column(
        children: [
          SurahCartouche(
            onTap: () => _askPlaySurah(l, n),
            child: Column(
              children: [
                Text(
                  info.arabicName,
                  style: TextStyle(
                    fontFamily: AppType.quran,
                    fontSize: 40,
                    height: 1.8,
                    color: c.primary,
                  ),
                ),
                Text(info.transliteration, style: t.titleLarge),
                Text(
                  '${info.englishName}, ${l.ayatCount(info.ayat)}',
                  style: t.labelMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (parts.basmala != null) ...[
            const SizedBox(height: Space.l),
            Text(
              parts.basmala!,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppType.quran,
                fontSize: 28,
                height: 2.0,
                color: c.accentText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _verse(BuildContext context, Ayah a, double scale) {
    final c = context.colors;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final parts = splitBasmala(a, widget.services.basmala);
    final playing =
        _player.playing &&
        _player.currentSurah == a.surah &&
        _player.currentAyah == a.ayah;
    final selected = playing || _selected == (a.surah, a.ayah);
    final show = widget.services.settings.value.showTranslations;
    return Column(
      children: [
        InkWell(
          onTap: () => _showActions(a),
          child: Container(
            color: selected ? c.mist : Colors.transparent,
            padding: const EdgeInsets.symmetric(
              horizontal: Space.page,
              vertical: Space.m,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.services.settings.value.stop == (a.surah, a.ayah))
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
                        text: ' \uFD3F${_digits(a.ayah)}\uFD3E',
                        style: TextStyle(
                          color: c.accentText,
                          fontSize: 26 * scale,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                  style: type.quranText(c, scale),
                ),
                if (show)
                  for (final t in _translations)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.s),
                      child: Directionality(
                        textDirection: isRtlLanguage(t.meta.id.split('.').first)
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: Text(
                          t.verses['${a.surah}:${a.ayah}'] ?? '',
                          style: type.reading(
                            c,
                            lang: t.meta.id.split('.').first,
                          ),
                        ),
                      ),
                    ),
                if (_bookmarked.contains(_id(a)))
                  Padding(
                    padding: const EdgeInsets.only(top: Space.s),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Icon(
                        Icons.bookmark,
                        size: 18,
                        color: c.accentText,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: Divider(height: 1, color: c.line),
        ),
      ],
    );
  }

  String _digits(int n) => n
      .toString()
      .split('')
      .map((d) => String.fromCharCode(0x0660 + int.parse(d)))
      .join();

  Widget _end(BuildContext context, AppLocalizations l) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(Space.l),
      child: CreamCard(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          children: [
            const OrnamentDivider(),
            const SizedBox(height: Space.m),
            Text(
              l.fullQuranEnd,
              textAlign: TextAlign.center,
              style: t.titleLarge,
            ),
            const SizedBox(height: Space.m),
            Text(
              l.khatmDuaPending,
              textAlign: TextAlign.center,
              style: t.bodyMedium!.copyWith(color: c.quiet),
            ),
            const SizedBox(height: Space.l),
            FilledButton(
              onPressed: () => _scroll.scrollTo(
                index: 0,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeInOutCubic,
              ),
              child: Text(l.fullQuranAgain),
            ),
          ],
        ),
      ),
    );
  }
}
