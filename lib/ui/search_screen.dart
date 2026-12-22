import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/adhkar/adhkar.dart';
import '../features/quran/translation_importer.dart';
import '../features/search/adhkar_search.dart';
import '../features/search/quran_search.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;
import 'reader_screen.dart';

Future<void> openSearch(BuildContext context, AppServices services) =>
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => SearchScreen(services: services)));

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.services,
    this.initialQuery = '',
  });
  final AppServices services;
  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  List<Translation> _translations = const [];
  SearchResults _results = const SearchResults([], []);
  String _query = '';
  List<AdhkarCategory> _adhkar = const [];
  List<DhikrHit> _dhikrHits = const [];

  @override
  void initState() {
    super.initState();
    _loadTranslations();
    loadAdhkar(rootBundle).then((a) {
      if (mounted) setState(() => _adhkar = a);
    }, onError: (_) {});
  }

  Future<void> _loadTranslations() async {
    final ids = widget.services.settings.value.translationIds;
    final loaded = [
      for (final id in ids) await widget.services.translation(id),
    ];
    if (!mounted) return;
    setState(() => _translations = loaded);
    if (widget.initialQuery.isNotEmpty) {
      _controller.text = widget.initialQuery;
      _run(widget.initialQuery);
    }
  }

  void _run(String q) {
    setState(() {
      _query = q;
      _results = widget.services.search.search(q, translations: _translations);
      _dhikrHits = searchAdhkar(_adhkar, q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final svc = widget.services;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsetsDirectional.only(end: Space.page),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l.searchHint,
              prefixIcon: Icon(Icons.search, color: c.quiet),
            ),
            onChanged: _run,
          ),
        ),
      ),
      body: _query.trim().isEmpty
          ? EmptyState(title: l.searchTitle, body: l.searchEmpty)
          : _results.isEmpty && _dhikrHits.isEmpty
          ? EmptyState(title: l.noResults, body: l.searchEmpty)
          : ListView(
              padding: const EdgeInsets.only(bottom: Space.huge),
              children: [
                if (_results.surahs.isNotEmpty) SectionTitle(l.searchSurahs),
                for (final s in _results.surahs)
                  HairlineRow(
                    title: surahLabel(context, s),
                    subtitle: s.englishName,
                    trailing: Text(
                      s.arabicName,
                      style: TextStyle(
                        fontFamily: AppType.quran,
                        fontSize: 24,
                        color: c.primary,
                      ),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ReaderScreen(services: svc, surah: s.number),
                      ),
                    ),
                  ),
                if (_dhikrHits.isNotEmpty) SectionTitle(l.searchAdhkar),
                for (final h in _dhikrHits)
                  HairlineRow(
                    title: contentIsArabic(context)
                        ? h.dhikr.hadith.claimAr
                        : h.dhikr.hadith.claimEn,
                    subtitle:
                        '${contentIsArabic(context) ? h.dhikr.hadith.bookNameAr : h.dhikr.hadith.bookName}, ${h.dhikr.hadith.number}',
                    onTap: () => showAppSheet<void>(
                      context,
                      builder: (_) => SafeArea(
                        child: SingleChildScrollView(
                          child: GuideHadithCard(h.dhikr.hadith),
                        ),
                      ),
                    ),
                  ),
                if (_results.verses.isNotEmpty) SectionTitle(l.searchVerses),
                for (final v in _results.verses) _verseRow(context, v, c, t),
              ],
            ),
    );
  }

  Widget _verseRow(BuildContext context, VerseHit v, AppColors c, TextTheme t) {
    final svc = widget.services;
    final arabic = v.sourceId == 'ar';
    final source = arabic
        ? null
        : _translations.where((x) => x.meta.id == v.sourceId).firstOrNull;
    final lang = v.sourceId.split('.').first;
    final surah = svc.surahs[v.surah - 1];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 4),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.l,
          vertical: Space.m,
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ReaderScreen(
              services: svc,
              surah: v.surah,
              initialAyah: v.ayah,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Directionality(
              textDirection: arabic || isRtlLanguage(lang)
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Text(
                v.snippet,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: arabic
                    ? TextStyle(
                        fontFamily: AppType.quran,
                        fontSize: 24,
                        height: 1.9,
                        color: c.ink,
                      )
                    : AppType(Localizations.localeOf(context).languageCode)
                          .reading(c, lang: lang),
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              '${verseRef(context, surah, v.ayah)}${source == null ? '' : ', ${isolate(source.meta.name.trim())}'}',
              style: t.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
