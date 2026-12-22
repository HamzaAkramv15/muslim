import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../l10n/app_localizations.dart';
import 'hadith_screens.dart';
import 'search_screen.dart';
import 'names_screen.dart';
import 'prophets_screen.dart';
import 'sahaba_screen.dart';
import 'stories_screen.dart';
import 'zakat_screen.dart';
import 'story_screen.dart';

/// Learn: an illustrated front for what can be learned. Only what is real is
/// switchable (Quran reading, prayer times, the Quran-only Surah Yusuf study).
/// Everything else is shown, dimmed, with the reason: waiting for source review.
/// Scenes behind prophet-related titles contain no people.
class LearnScreen extends StatelessWidget {
  const LearnScreen({
    super.key,
    required this.services,
    required this.onOpenTab,
  });
  final AppServices services;
  final void Function(int) onOpenTab;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final top = MediaQuery.paddingOf(context).top;
    final pending = [];
    final more = [l.learnSunnah, l.learnDuas];
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.huge),
      children: [
        SceneHeader(
          image: 'assets/images/scenes/desert_ruins_oasis.webp',
          height: 300 + top,
          alignment: const Alignment(0, 0.2),
          scrim: 0.42,
          fadeStart: 0.9,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              Space.page,
              top + Space.s,
              Space.s,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    tooltip: l.searchTitle,
                    icon: const Icon(Icons.search, color: Color(0xFFF4EBDA)),
                    onPressed: () => openSearch(context, services),
                  ),
                ),
                const Spacer(),
                Text(
                  l.navLearn,
                  style: t.displayLarge!.copyWith(
                    color: const Color(0xFFF7F0DF),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: Space.page),
                  child: Text(
                    l.learnIntro,
                    style: t.bodyMedium!.copyWith(
                      color: const Color(0xFFEDE3CC),
                    ),
                  ),
                ),
                const SizedBox(height: Space.xl),
              ],
            ),
          ),
        ),
        SectionTitle(l.learnToday),
        Reveal(
          delay: const Duration(milliseconds: 150),
          child: _hero(context, l, c, t),
        ),
        const SizedBox(height: Space.s),
        cascade(
          1,
          _tile(
            c,
            t,
            Icons.menu_book_outlined,
            l.learnTodayQuran,
            () => onOpenTab(1),
          ),
        ),
        cascade(
          2,
          _tile(c, t, Icons.schedule, l.learnTodayPrayer, () => onOpenTab(3)),
        ),
        SectionTitle(l.learnSoon),
        SizedBox(
          height: 218,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            itemCount: pending.length,
            separatorBuilder: (_, _) => const SizedBox(width: Space.m),
            itemBuilder: (_, i) => cascade(
              i + 2,
              _pendingCard(c, t, l, pending[i].$1, pending[i].$2),
            ),
          ),
        ),
        const SizedBox(height: Space.m),
        _tile(
          c,
          t,
          Icons.format_quote,
          l.hadithTitle,
          () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => HadithLibraryScreen(services: services),
            ),
          ),
        ),
        _tile(
          c,
          t,
          Icons.auto_stories_outlined,
          l.storiesTitle,
          () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const StoriesScreen())),
        ),
        _tile(
          c,
          t,
          Icons.shield_moon_outlined,
          l.caliphsStoriesTitle,
          () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const StoriesScreen(kind: StoryKind.caliphs),
            ),
          ),
        ),
        _tile(
          c,
          t,
          Icons.favorite_border,
          l.womenStoriesTitle,
          () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const StoriesScreen(kind: StoryKind.women),
            ),
          ),
        ),
        _tile(
          c,
          t,
          Icons.groups_outlined,
          l.sahabaTitle,
          () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const SahabaScreen())),
        ),
        _tile(
          c,
          t,
          Icons.history_edu_outlined,
          l.prophetsTitle,
          () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const ProphetsScreen())),
        ),
        _tile(
          c,
          t,
          Icons.auto_awesome_outlined,
          l.namesTitle,
          () =>
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const NamesScreen())),
        ),
        _tile(
          c,
          t,
          Icons.calculate_outlined,
          l.zakatTitle,
          () =>
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ZakatScreen())),
        ),
        for (final m in more)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.l,
              vertical: 3,
            ),
            child: Opacity(
              opacity: 0.8,
              child: CreamCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.l,
                  vertical: Space.m,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(m, style: t.titleMedium)),
                    Icon(Icons.lock_outline, size: 18, color: c.quiet),
                    const SizedBox(width: Space.s),
                    Text(l.learnPending, style: t.labelMedium),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _hero(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    TextTheme t,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => StoryScreen(services: services)),
          ),
          child: SizedBox(
            height: 190,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ExcludeSemantics(
                  child: Image.asset(
                    'assets/images/scenes/desert_city_dusk.webp',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, 0.3),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF10231A).withValues(alpha: 0.05),
                        const Color(0xFF10231A).withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        l.storyStudyRow,
                        style: t.headlineMedium!.copyWith(
                          color: const Color(0xFFF7F0DF),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.storyStudyRowHint,
                        style: t.bodyMedium!.copyWith(
                          color: const Color(0xFFE6DCC4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(
    AppColors c,
    TextTheme t,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 3),
      child: CreamCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.l,
          vertical: Space.m,
        ),
        child: Row(
          children: [
            Icon(icon, color: c.primary),
            const SizedBox(width: Space.m),
            Expanded(child: Text(title, style: t.titleMedium)),
            Icon(Icons.chevron_right, color: c.quiet),
          ],
        ),
      ),
    );
  }

  Widget _pendingCard(
    AppColors c,
    TextTheme t,
    AppLocalizations l,
    String title,
    String image,
  ) {
    return SizedBox(
      width: 164,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  Color(0x66F4EBDA),
                  BlendMode.srcATop,
                ),
                child: Image.asset(image, fit: BoxFit.cover),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.35, 1],
                  colors: [Colors.transparent, c.surface],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(title, style: t.titleMedium),
                  const SizedBox(height: Space.xs),
                  StatusBadge(l.learnPending),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
