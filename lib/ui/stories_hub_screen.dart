import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/stories/stories_data.dart';
import '../features/stories/story_art.dart';
import '../l10n/app_localizations.dart';
import 'stories_screen.dart';

/// The four story books as collections, with a picture each (see
/// story_art.dart). Chapter counts come from the books themselves.
class StoriesHubScreen extends StatelessWidget {
  const StoriesHubScreen({super.key});

  String _title(AppLocalizations l, StoryKind k) => switch (k) {
    StoryKind.prophets => l.storiesTitle,
    StoryKind.sahaba => l.sahabaStoriesTitle,
    StoryKind.caliphs => l.caliphsStoriesTitle,
    StoryKind.women => l.womenStoriesTitle,
  };

  String _hint(AppLocalizations l, StoryKind k) => switch (k) {
    StoryKind.prophets => 'Adam → Muhammad',
    StoryKind.sahaba => l.sahabaStoriesHint,
    StoryKind.caliphs => l.caliphsStoriesHint,
    StoryKind.women => l.womenStoriesHint,
  };

  /// A representative picture for each book: a chapter that has its own.
  String _cover(StoryKind k) => switch (k) {
    StoryKind.prophets => storyArt('prophets', 'nuh', 0),
    StoryKind.sahaba => storyArt('sahaba', 'c4', 0),
    StoryKind.caliphs => storyArt('caliphs', 'umar', 0),
    StoryKind.women => storyArt('women', 'khadeejah', 0),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.storiesHubTitle,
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
            child: Text(l.storiesHubIntro, style: t.bodyMedium),
          ),
          for (final k in StoryKind.values)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.l,
                vertical: Space.xs,
              ),
              child: _Tile(
                key: Key('collection-${k.name}'),
                title: _title(l, k),
                hint: _hint(l, k),
                art: _cover(k),
                asset: k.asset,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => StoriesScreen(kind: k)),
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
              l.storiesNote,
              textAlign: TextAlign.center,
              style: t.labelMedium!.copyWith(color: c.quiet),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.title,
    required this.hint,
    required this.art,
    required this.asset,
    required this.onTap,
  });
  final String title, hint, art, asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return CreamCard(
      radius: 18,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: ExcludeSemantics(
              child: Image.asset(
                art,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Space.l),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.titleMedium),
                      const SizedBox(height: 2),
                      Text(hint, style: t.bodySmall),
                      FutureBuilder<StoriesBook>(
                        future: loadStories(rootBundle, asset),
                        builder: (context, snap) {
                          final n = snap.data?.chapters.length;
                          return Padding(
                            padding: const EdgeInsets.only(top: Space.xs),
                            child: Text(
                              n == null ? '' : l.storiesCollectionCount(n),
                              style: t.labelMedium!.copyWith(
                                color: c.accentText,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: c.quiet),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
