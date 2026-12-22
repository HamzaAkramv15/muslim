import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/prayer/prayer_guide.dart' show GuideHadith;
import '../features/sahaba/sahaba_data.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;
import 'stories_screen.dart';

/// The Companions: a book of stories about sixty of them, and for each one the
/// hadith that name them, split into virtues and incidents (mawaqif).
class SahabaScreen extends StatefulWidget {
  const SahabaScreen({super.key});

  @override
  State<SahabaScreen> createState() => _SahabaScreenState();
}

class _SahabaScreenState extends State<SahabaScreen> {
  final _data = loadSahaba(rootBundle);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: FutureBuilder<SahabaData>(
        future: _data,
        builder: (context, snap) {
          final d = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: l.sahabaTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/night_arch_crescent.webp'
                    : 'assets/images/scenes/watercolor_courtyard.webp',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.page,
                  Space.m,
                  Space.page,
                  Space.s,
                ),
                child: Text(l.sahabaIntro, style: t.bodyMedium),
              ),
              HairlineRow(
                leading: Icon(Icons.auto_stories_outlined, color: c.primary),
                title: l.sahabaStoriesTitle,
                subtitle: l.sahabaStoriesHint,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const StoriesScreen(kind: StoryKind.sahaba),
                  ),
                ),
              ),
              HairlineRow(
                leading: Icon(Icons.shield_moon_outlined, color: c.primary),
                title: l.caliphsStoriesTitle,
                subtitle: l.caliphsStoriesHint,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        const StoriesScreen(kind: StoryKind.caliphs),
                  ),
                ),
              ),
              HairlineRow(
                leading: Icon(Icons.favorite_border, color: c.primary),
                title: l.womenStoriesTitle,
                subtitle: l.womenStoriesHint,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const StoriesScreen(kind: StoryKind.women),
                  ),
                ),
              ),
              SectionTitle(l.sahabaHadithTitle),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (d == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                for (final p in d.people)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.l,
                      vertical: 3,
                    ),
                    child: CreamCard(
                      radius: 16,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CompanionScreen(person: p),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: Space.m,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ar ? p.nameAr : p.nameEn,
                                  style: t.titleSmall,
                                ),
                                Text(
                                  l.sahabaCounts(
                                    p.virtues.length,
                                    p.incidents.length,
                                  ),
                                  style: t.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: c.quiet),
                        ],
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
                    l.sahabaNote,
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
}

class CompanionScreen extends StatelessWidget {
  const CompanionScreen({super.key, required this.person});
  final CompanionEntry person;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ar = contentIsArabic(context);
    // rows: header, [virtues title, cards], [incidents title, cards]
    final items = <Object>[
      if (person.virtues.isNotEmpty) ...[l.sahabaVirtues, ...person.virtues],
      if (person.incidents.isNotEmpty) ...[
        l.sahabaIncidents,
        ...person.incidents,
      ],
    ];
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: Space.huge),
        itemCount: items.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return PageHeader(
              title: ar ? person.nameAr : person.nameEn,
              back: true,
              image: dark
                  ? 'assets/images/scenes/night_arch_crescent.webp'
                  : 'assets/images/scenes/watercolor_courtyard.webp',
            );
          }
          final x = items[i - 1];
          if (x is String) return SectionTitle(x);
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.l,
              vertical: Space.xs,
            ),
            child: GuideHadithCard(x as GuideHadith),
          );
        },
      ),
    );
  }
}
