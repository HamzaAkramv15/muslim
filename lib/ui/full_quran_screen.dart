import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/quran/quran_importer.dart';
import '../features/quran/surah_info.dart';
import '../features/quran/translation_importer.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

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
    final first = pos.where((p) => p.itemTrailingEdge > 0).map((p) => p.index).fold<int>(_items.length, (a, b) => a < b ? a : b);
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
        st.update(st.value.copyWith(lastReadSurah: item.ayah.surah, lastReadAyah: item.ayah.ayah));
      });
    }
  }

  @override
  void dispose() {
    _save?.cancel();
    _positions.itemPositions.removeListener(_onScroll);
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
        padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xl),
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
        actions: [
          IconButton(tooltip: l.fullQuranJump, icon: const Icon(Icons.format_list_numbered), onPressed: _jump),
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
    );
  }

  Widget _header(BuildContext context, AppLocalizations l, int n) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final info = widget.services.surahs[n - 1];
    final first = widget.services.quran.firstWhere((a) => a.surah == n && a.ayah == 1);
    final parts = splitBasmala(first, widget.services.basmala);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.xl, Space.l, Space.m),
      child: Column(children: [
        SurahCartouche(
          child: Column(children: [
            Text(info.arabicName,
                style: TextStyle(fontFamily: AppType.quran, fontSize: 40, height: 1.8, color: c.primary)),
            Text(info.transliteration, style: t.titleLarge),
            Text('${info.englishName}, ${l.ayatCount(info.ayat)}', style: t.labelMedium, textAlign: TextAlign.center),
          ]),
        ),
        if (parts.basmala != null) ...[
          const SizedBox(height: Space.l),
          Text(parts.basmala!,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: AppType.quran, fontSize: 28, height: 2.0, color: c.accentText)),
        ],
      ]),
    );
  }

  Widget _verse(BuildContext context, Ayah a, double scale) {
    final c = context.colors;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final parts = splitBasmala(a, widget.services.basmala);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.page, vertical: Space.m),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(text: parts.rest),
              TextSpan(
                  text: ' \uFD3F${_digits(a.ayah)}\uFD3E',
                  style: TextStyle(color: c.accentText, fontSize: 26 * scale)),
            ]),
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            style: type.quranText(c, scale),
          ),
          for (final t in _translations)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Directionality(
                textDirection: isRtlLanguage(t.meta.id.split('.').first) ? TextDirection.rtl : TextDirection.ltr,
                child: Text(t.verses['${a.surah}:${a.ayah}'] ?? '',
                    style: type.reading(c, lang: t.meta.id.split('.').first)),
              ),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.page),
        child: Divider(height: 1, color: c.line),
      ),
    ]);
  }

  String _digits(int n) =>
      n.toString().split('').map((d) => String.fromCharCode(0x0660 + int.parse(d))).join();

  Widget _end(BuildContext context, AppLocalizations l) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(Space.l),
      child: CreamCard(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(children: [
          const OrnamentDivider(),
          const SizedBox(height: Space.m),
          Text(l.fullQuranEnd, textAlign: TextAlign.center, style: t.titleLarge),
          const SizedBox(height: Space.m),
          Text(l.khatmDuaPending,
              textAlign: TextAlign.center, style: t.bodyMedium!.copyWith(color: c.quiet)),
          const SizedBox(height: Space.l),
          FilledButton(
            onPressed: () => _scroll.scrollTo(index: 0, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic),
            child: Text(l.fullQuranAgain),
          ),
        ]),
      ),
    );
  }
}
