import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/adhkar/adhkar.dart';
import '../features/adhkar/adhkar_tracker.dart';
import '../features/prayer/prayer_tracker.dart';
import '../features/tasbih/tasbih_counter.dart';
import '../l10n/app_localizations.dart';
import 'wudu_steps_screen.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;
import 'tasbih_screen.dart';

/// Adhkar and duas by time of day. Each one is a hadith from the hadith
/// books (the words are the hadith's own), with the gradings the dataset
/// gives. Stars and "said today" marks are private to this device.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, required this.services, required this.today});
  final AppServices services;

  /// The user's current date at their place.
  final DateTime today;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  final _data = loadAdhkar(rootBundle);
  late final _tracker = AdhkarTracker(widget.services.db);

  String get _day => PrayerTracker.dayKey(
    widget.today.year,
    widget.today.month,
    widget.today.day,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: FutureBuilder<List<AdhkarCategory>>(
        future: _data,
        builder: (context, snap) {
          final cats = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: l.adhkarTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/arch_night_lanterns.webp'
                    : 'assets/images/scenes/courtyard_arch_mosque.webp',
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (cats == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                StreamBuilder<Set<String>>(
                  stream: _tracker.watchFavourites(),
                  builder: (context, fav) {
                    final ids = fav.data ?? const <String>{};
                    final starred = [
                      for (final cat in cats)
                        for (final d in cat.items)
                          if (ids.contains(d.id)) d,
                    ];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionTitle(l.adhkarFavourites),
                        if (starred.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.page,
                            ),
                            child: Text(
                              l.adhkarNoFavourites,
                              style: t.bodyMedium!.copyWith(color: c.quiet),
                            ),
                          )
                        else
                          for (final d in starred)
                            DhikrTile(
                              dhikr: d,
                              services: widget.services,
                              tracker: _tracker,
                              day: _day,
                            ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: Space.m),
                for (final cat in cats)
                  HairlineRow(
                    leading: Icon(_icon(cat.id), color: c.primary),
                    title: ar ? cat.titleAr : cat.titleEn,
                    subtitle: '${cat.items.length + cat.quran.length}',
                    trailing: Icon(Icons.chevron_right, color: c.quiet),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AdhkarCategoryScreen(
                          services: widget.services,
                          category: cat,
                          all: cats,
                          today: widget.today,
                        ),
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
                    l.adhkarNote,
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

  IconData _icon(String id) => switch (id) {
    'morning' => Icons.wb_twilight_outlined,
    'sleep' => Icons.bedtime_outlined,
    'home' => Icons.home_outlined,
    'mosque' => Icons.mosque_outlined,
    'wudu' => Icons.water_drop_outlined,
    'food' => Icons.restaurant_outlined,
    'weather' => Icons.water_outlined,
    'friday' => Icons.event_outlined,
    _ => Icons.favorite_border,
  };
}

class AdhkarCategoryScreen extends StatelessWidget {
  const AdhkarCategoryScreen({
    super.key,
    required this.services,
    required this.category,
    required this.all,
    required this.today,
    this.highlightId,
  });
  final AppServices services;
  final AdhkarCategory category;

  /// A dhikr to show first, outlined (opened from the dhikr of the day).
  final String? highlightId;
  final List<AdhkarCategory> all;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ar = contentIsArabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tracker = AdhkarTracker(services.db);
    final day = PrayerTracker.dayKey(today.year, today.month, today.day);
    final byId = {
      for (final c in all)
        for (final d in c.items) d.id: d,
    };
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: ar ? category.titleAr : category.titleEn,
            back: true,
            image: dark
                ? 'assets/images/scenes/arch_night_lanterns.webp'
                : 'assets/images/scenes/courtyard_arch_mosque.webp',
          ),
          for (final q in category.quran)
            QuranDhikrCard(q: q, services: services, hadith: byId[q.hadithId]),
          if (category.quran.isNotEmpty) const SizedBox(height: Space.m),
          for (final d in [
            ...category.items.where((d) => d.id == highlightId),
            ...category.items.where((d) => d.id != highlightId),
          ])
            DhikrTile(
              dhikr: d,
              services: services,
              tracker: tracker,
              day: day,
              highlight: d.id == highlightId,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.l,
              Space.page,
              0,
            ),
            child: Text(
              l.adhkarNote,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium!
                  .copyWith(color: context.colors.quiet),
            ),
          ),
        ],
      ),
    );
  }
}

/// A hadith card with a star, a "said today" mark and, when the hadith states
/// a count, the count with a link to the counter.
class DhikrTile extends StatelessWidget {
  const DhikrTile({
    super.key,
    required this.dhikr,
    required this.services,
    required this.tracker,
    required this.day,
    this.highlight = false,
  });
  final bool highlight;
  final Dhikr dhikr;
  final AppServices services;
  final AdhkarTracker tracker;
  final String day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final count = dhikr.count;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: Space.m,
        vertical: Space.xs,
      ),
      padding: const EdgeInsets.symmetric(horizontal: Space.s),
      decoration: highlight
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.accent, width: 1.5),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuideHadithCard(dhikr.hadith),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.start,
            children: [
              StreamBuilder<Set<String>>(
                stream: tracker.watchFavourites(),
                builder: (context, s) {
                  final on = s.data?.contains(dhikr.id) ?? false;
                  return IconButton(
                    tooltip: l.adhkarStar,
                    isSelected: on,
                    icon: Icon(Icons.star_border, color: c.quiet),
                    selectedIcon: Icon(Icons.star, color: c.accent),
                    onPressed: () => tracker.toggleFavourite(dhikr.id),
                  );
                },
              ),
              StreamBuilder<Set<String>>(
                stream: tracker.watchDone(day),
                builder: (context, s) {
                  final done = s.data?.contains(dhikr.id) ?? false;
                  return TextButton.icon(
                    onPressed: () => tracker.toggleDone(dhikr.id, day),
                    icon: Icon(
                      done ? Icons.check_circle : Icons.circle_outlined,
                      color: done ? c.primary : c.quiet,
                    ),
                    label: Text(
                      done ? l.adhkarDoneToday : l.adhkarMarkDone,
                      style: t.labelLarge,
                    ),
                  );
                },
              ),
              if (count != null)
                TextButton(
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    final counter = await TasbihCounter.load();
                    await counter.setTarget(count);
                    await counter.reset();
                    nav.push(
                      MaterialPageRoute(
                        builder: (_) => TasbihScreen(counter: counter),
                      ),
                    );
                  },
                  child: Text('$count · ${l.adhkarOpenCounter}'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A dhikr that is itself Quran: the unchanged Tanzil text, paired with the
/// hadith that says to recite it.
class QuranDhikrCard extends StatelessWidget {
  const QuranDhikrCard({
    super.key,
    required this.q,
    required this.services,
    required this.hadith,
  });
  final QuranDhikr q;
  final AppServices services;
  final Dhikr? hadith;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final text = services.quran
        .where((a) => a.surah == q.surah && a.ayah >= q.from && a.ayah <= q.to)
        .map((a) => a.text)
        .join(' ');
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.xs,
      ),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.all(Space.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${ar ? q.titleAr : q.titleEn} (${q.surah}:${q.from}${q.to == q.from ? '' : '-${q.to}'})',
              style: t.titleMedium!.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: Space.s),
            Text(
              text,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppType.quran,
                fontSize: 26,
                height: 2,
                color: c.ink,
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              l.adhkarQuranRead,
              style: t.labelMedium!.copyWith(color: c.quiet),
            ),
            if (hadith != null) ...[
              const SizedBox(height: Space.s),
              Text(
                l.adhkarQuranHadith,
                style: t.labelMedium!.copyWith(color: c.accentText),
              ),
              const SizedBox(height: 2),
              Text(
                l.hadithRef(
                  ar ? hadith!.hadith.bookNameAr : hadith!.hadith.bookName,
                  '${hadith!.hadith.number}',
                ),
                style: t.labelLarge!.copyWith(color: c.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Wudu, Duha, the night prayer, Witr and Istikhara: hadith only, grouped.
class WorshipGuidesScreen extends StatefulWidget {
  const WorshipGuidesScreen({super.key});

  @override
  State<WorshipGuidesScreen> createState() => _WorshipGuidesScreenState();
}

class _WorshipGuidesScreenState extends State<WorshipGuidesScreen> {
  final _data = loadWorshipGuides(rootBundle);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: FutureBuilder<List<AdhkarCategory>>(
        future: _data,
        builder: (context, snap) {
          final cats = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: l.worshipTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/night_arch_crescent.webp'
                    : 'assets/images/scenes/arch_sunset_plaza.webp',
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (cats == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                HairlineRow(
                  leading: Icon(Icons.water_drop_outlined, color: c.primary),
                  title: l.wuduStepsTitle,
                  subtitle: l.wuduStepsHint,
                  trailing: Icon(Icons.chevron_right, color: c.quiet),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WuduStepsScreen()),
                  ),
                ),
                for (final cat in cats) ...[
                  SectionTitle(ar ? cat.titleAr : cat.titleEn),
                  for (final d in cat.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: Space.xs,
                      ),
                      child: GuideHadithCard(d.hadith),
                    ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.l,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    '${l.worshipDifferences}\n\n${l.worshipNote}',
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
