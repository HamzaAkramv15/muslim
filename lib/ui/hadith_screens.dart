import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/hadith/hadith_data.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'hadith_topics_screen.dart';

bool _ar(BuildContext c) => contentIsArabic(c);

String _bookName(BuildContext c, String name, String nameAr) =>
    _ar(c) ? nameAr : name;

/// The hadith library: bundled short collections, then the large books that
/// are downloaded once (checksum-verified) and read offline.
class HadithLibraryScreen extends StatefulWidget {
  const HadithLibraryScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<HadithLibraryScreen> createState() => _HadithLibraryScreenState();
}

class _HadithLibraryScreenState extends State<HadithLibraryScreen> {
  final _progress = <String, double>{};
  String? _error;

  Future<void> _download(HadithLibrary lib, DownloadableBook b) async {
    setState(() {
      _progress[b.id] = 0;
      _error = null;
    });
    try {
      await lib.download(
        b,
        onProgress: (p) {
          if (mounted) setState(() => _progress[b.id] = p);
        },
      );
    } catch (e) {
      if (mounted) {
        setState(
          () => _error =
              '${AppLocalizations.of(context).hadithDownloadFailed}\n$e',
        );
      }
    }
    if (mounted) setState(() => _progress.remove(b.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final lib = widget.services.hadith;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.hadithTitle,
            back: true,
            image: 'assets/images/scenes/library_interior.webp',
          ),
          if (lib == null)
            Padding(
              padding: const EdgeInsets.all(Space.page),
              child: Text(l.dataError, style: t.bodyMedium),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.l,
                vertical: Space.s,
              ),
              child: CreamCard(
                radius: 16,
                padding: const EdgeInsets.all(Space.m),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        HadithTopicsScreen(services: widget.services),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.explore_outlined, color: c.primary),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.hadithTopicsTitle, style: t.titleMedium),
                          Text(l.hadithTopicsCardSub, style: t.bodySmall),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: c.quiet),
                  ],
                ),
              ),
            ),
            SectionTitle(l.hadithOnDevice),
            for (final (i, b) in lib.bundled.indexed)
              cascade(
                i,
                HairlineRow(
                  title: _bookName(context, b.name, b.nameAr),
                  subtitle: l.hadithCount(b.entries.length),
                  trailing: Icon(Icons.chevron_right, color: c.quiet),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => HadithBookScreen(book: b),
                    ),
                  ),
                ),
              ),
            SectionTitle(l.hadithToDownload),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                child: Text(
                  _error!,
                  style: t.bodyMedium!.copyWith(color: c.error),
                ),
              ),
            for (final b in lib.downloadable)
              _downloadRow(context, lib, b, l, c),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.xl,
              Space.page,
              0,
            ),
            child: Text(
              l.hadithSourceNote,
              textAlign: TextAlign.center,
              style: t.labelMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _downloadRow(
    BuildContext context,
    HadithLibrary lib,
    DownloadableBook b,
    AppLocalizations l,
    AppColors c,
  ) {
    final have = lib.isDownloaded(b);
    final busy = _progress[b.id];
    final mb = (b.totalBytes / 1048576).toStringAsFixed(1);
    return HairlineRow(
      title: _bookName(context, b.name, b.nameAr),
      subtitle: busy != null
          ? l.hadithDownloading
          : (have ? l.hadithOnDevice : l.hadithDownload(mb)),
      trailing: busy != null
          ? SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                value: busy == 0 ? null : busy,
                strokeWidth: 3,
              ),
            )
          : Icon(have ? Icons.chevron_right : Icons.download, color: c.primary),
      onTap: busy != null
          ? null
          : have
          ? () async {
              try {
                final book = await lib.open(b);
                if (!context.mounted) return;
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => HadithBookScreen(book: book),
                      ),
                    )
                    .then((_) => setState(() {}));
              } catch (e) {
                if (mounted)
                  setState(() => _error = '${l.hadithDownloadFailed}\n$e');
              }
            }
          : () => _download(lib, b),
    );
  }
}

/// A collection: chapters first for big books, straight to the list for the
/// short ones.
class HadithBookScreen extends StatelessWidget {
  const HadithBookScreen({super.key, required this.book});
  final HadithBook book;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final sections = book.usedSections;
    if (sections.length <= 1 || book.entries.length <= 60) {
      return HadithListScreen(
        book: book,
        entries: book.entries,
        title: _bookName(context, book.name, book.nameAr),
      );
    }
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: _bookName(context, book.name, book.nameAr),
            back: true,
            image: 'assets/images/scenes/library_interior.webp',
          ),
          for (final (i, s) in sections.indexed)
            cascade(
              i,
              HairlineRow(
                title: (book.sections[s]?.trim().isNotEmpty ?? false)
                    ? book.sections[s]!.trim()
                    : l.hadithChapter(s),
                subtitle: l.hadithCount(book.inSection(s).length),
                trailing: Icon(Icons.chevron_right, color: c.quiet),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HadithListScreen(
                      book: book,
                      entries: book.inSection(s),
                      title: book.sections[s]?.trim().isNotEmpty == true
                          ? book.sections[s]!.trim()
                          : l.hadithChapter(s),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HadithListScreen extends StatelessWidget {
  const HadithListScreen({
    super.key,
    required this.book,
    required this.entries,
    required this.title,
  });
  final HadithBook book;
  final List<HadithEntry> entries;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageHeader(
              title: title,
              back: true,
              image: 'assets/images/scenes/library_interior.webp',
            ),
          ),
          SliverList.builder(
            itemCount: entries.length,
            itemBuilder: (_, i) {
              final e = entries[i];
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
                      builder: (_) => HadithDetailScreen(book: book, entry: e),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '#${e.numberLabel}',
                        style: t.labelMedium!.copyWith(color: c.accentText),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        e.arabic.isNotEmpty ? e.arabic : e.english,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textDirection: e.arabic.isNotEmpty
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: e.arabic.isNotEmpty
                            ? TextStyle(
                                fontFamily: AppType.arabicDisplay,
                                fontSize: 20,
                                height: 1.9,
                                color: c.ink,
                              )
                            : AppType('en').reading(c, lang: 'en'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: Space.huge)),
        ],
      ),
    );
  }
}

class HadithDetailScreen extends StatelessWidget {
  const HadithDetailScreen({
    super.key,
    required this.book,
    required this.entry,
  });
  final HadithBook book;
  final HadithEntry entry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final name = _bookName(context, book.name, book.nameAr);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: name,
            back: true,
            image: 'assets/images/scenes/library_interior.webp',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: CreamCard(
              padding: const EdgeInsets.all(Space.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.hadithRef(name, entry.numberLabel),
                    style: t.labelLarge!.copyWith(color: c.accentText),
                  ),
                  const SizedBox(height: Space.m),
                  if (entry.arabic.isNotEmpty) ...[
                    SelectableText(
                      entry.arabic,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: AppType.arabicDisplay,
                        fontSize: 26,
                        height: 2.0,
                        color: c.ink,
                      ),
                    ),
                    const OrnamentDivider(),
                  ] else
                    Text(
                      l.hadithNoArabic,
                      style: t.bodyMedium!.copyWith(color: c.quiet),
                    ),
                  const SizedBox(height: Space.m),
                  if (entry.english.isNotEmpty)
                    SelectableText(
                      entry.english,
                      textDirection: TextDirection.ltr,
                      style: AppType('en').reading(c, lang: 'en'),
                    )
                  else
                    Text(
                      l.hadithNoEnglish,
                      style: t.bodyMedium!.copyWith(color: c.quiet),
                    ),
                ],
              ),
            ),
          ),
          SectionTitle(l.hadithExplainTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            child: Text(
              l.hadithExplainGap,
              style: t.bodyMedium!.copyWith(color: c.quiet),
            ),
          ),
          SectionTitle(l.hadithGradings),
          if (entry.grades.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.page),
              child: Text(
                l.hadithNoGrading,
                style: t.bodyMedium!.copyWith(color: c.quiet),
              ),
            )
          else
            for (final g in entry.grades)
              HairlineRow(title: g.grade, subtitle: g.by),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.xl,
              Space.page,
              0,
            ),
            child: Text(
              l.hadithSourceNote,
              textAlign: TextAlign.center,
              style: t.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
