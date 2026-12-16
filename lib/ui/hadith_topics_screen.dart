import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/hadith/topics.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'hadith_screens.dart';

bool _isAr(BuildContext c) => contentIsArabic(c);

/// "What are you looking for?": pick a feeling or subject (sad, generosity,
/// knowledge, cleanliness...) or type your own words. Searches every book that
/// is on the device, bundled and downloaded.
class HadithTopicsScreen extends StatefulWidget {
  const HadithTopicsScreen({super.key, required this.services});
  final AppServices services;
  @override
  State<HadithTopicsScreen> createState() => _HadithTopicsScreenState();
}

class _HadithTopicsScreenState extends State<HadithTopicsScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _open({HadithTopic? topic, String? query}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HadithTopicResultsScreen(
          services: widget.services,
          topic: topic,
          query: query,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.hadithTopicsTitle,
            back: true,
            image: 'assets/images/scenes/library_interior.webp',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.m,
              Space.page,
              Space.s,
            ),
            child: TextField(
              controller: _text,
              textInputAction: TextInputAction.search,
              onSubmitted: (v) =>
                  v.trim().isEmpty ? null : _open(query: v.trim()),
              decoration: InputDecoration(
                hintText: l.hadithTopicsHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  tooltip: l.searchTitle,
                  onPressed: () => _text.text.trim().isEmpty
                      ? null
                      : _open(query: _text.text.trim()),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            child: Text(l.hadithTopicsNote, style: t.labelMedium),
          ),
          const SizedBox(height: Space.m),
          for (final topic in hadithTopics)
            HairlineRow(
              title: _isAr(context) ? topic.ar : topic.en,
              trailing: Icon(Icons.chevron_right, color: c.quiet),
              onTap: () => _open(topic: topic),
            ),
        ],
      ),
    );
  }
}

class HadithTopicResultsScreen extends StatefulWidget {
  const HadithTopicResultsScreen({
    super.key,
    required this.services,
    this.topic,
    this.query,
  });
  final AppServices services;
  final HadithTopic? topic;
  final String? query;
  @override
  State<HadithTopicResultsScreen> createState() =>
      _HadithTopicResultsScreenState();
}

class _HadithTopicResultsScreenState extends State<HadithTopicResultsScreen> {
  late final Future<(List<TopicHit>, int)> _hits = _run();

  Future<(List<TopicHit>, int)> _run() async {
    final lib = widget.services.hadith;
    if (lib == null) return (<TopicHit>[], 0);
    final books = [...lib.bundled];
    for (final b in lib.downloadable) {
      if (lib.isDownloaded(b)) {
        try {
          books.add(await lib.open(b));
        } catch (_) {
          /* a damaged book is skipped; the library screen reports it */
        }
      }
    }
    final t = widget.topic;
    final hits = t != null
        ? await searchHadithAsync(books, words: t.words, phrases: t.phrases)
        : await searchHadithAsync(books, words: queryWords(widget.query ?? ''));
    return (hits, books.length);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final title = widget.topic == null
        ? widget.query!
        : (_isAr(context) ? widget.topic!.ar : widget.topic!.en);
    return Scaffold(
      body: FutureBuilder<(List<TopicHit>, int)>(
        future: _hits,
        builder: (context, snap) {
          final hits = snap.data?.$1;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: PageHeader(
                  title: title,
                  back: true,
                  image: 'assets/images/scenes/library_interior.webp',
                ),
              ),
              if (hits == null)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.page,
                      Space.m,
                      Space.page,
                      Space.s,
                    ),
                    child: Text(
                      hits.isEmpty
                          ? l.hadithTopicsNone
                          : l.hadithTopicsFound(hits.length, snap.data!.$2),
                      style: t.labelMedium,
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: hits.length,
                  itemBuilder: (_, i) {
                    final h = hits[i];
                    final name = _isAr(context) ? h.book.nameAr : h.book.name;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: 4,
                      ),
                      child: CreamCard(
                        radius: 16,
                        padding: const EdgeInsets.all(Space.m),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HadithDetailScreen(
                              book: h.book,
                              entry: h.entry,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l.hadithRef(name, h.entry.numberLabel),
                              style: t.labelLarge!.copyWith(
                                color: c.accentText,
                              ),
                            ),
                            const SizedBox(height: Space.xs),
                            Text(
                              h.entry.english,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: AppType('en').reading(c, lang: 'en'),
                            ),
                            const SizedBox(height: Space.xs),
                            Text(
                              l.hadithTopicsMatched(
                                h.matched.take(4).join(', '),
                              ),
                              style: t.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: Space.huge)),
            ],
          );
        },
      ),
    );
  }
}
