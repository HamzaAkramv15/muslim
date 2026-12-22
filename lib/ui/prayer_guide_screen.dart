import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/prayer/prayer_guide.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

const _scenes = {
  'fajr': 'assets/images/scenes/night_arch_crescent.webp',
  'dhuhr': 'assets/images/scenes/courtyard_arch_mosque.webp',
  'asr': 'assets/images/scenes/arch_sunset_plaza.webp',
  'maghrib': 'assets/images/scenes/desert_city_dusk.webp',
  'isha': 'assets/images/scenes/arch_night_lanterns.webp',
};

/// About one prayer: its sunnah prayers, what the Prophet recited in it and
/// reminders, each as a sourced hadith. Loaded from the verified guide file.
class PrayerGuideScreen extends StatelessWidget {
  const PrayerGuideScreen({super.key, required this.prayer});
  final Prayer prayer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final id = prayer.name;
    return Scaffold(
      body: FutureBuilder<Map<String, PrayerGuide>>(
        future: loadPrayerGuides(rootBundle),
        builder: (context, snap) {
          final guide = snap.data?[id];
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: prayerLabel(contentL(context), prayer),
                back: true,
                image: _scenes[id] ?? _scenes['dhuhr']!,
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (guide == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                _section(context, l.prayerGuideSunnah, guide.sunnah),
                _section(context, l.prayerGuideRecited, guide.recited),
                _section(context, l.prayerGuideReminders, guide.reminders),
                _section(context, l.prayerGuideAfter, guide.after),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.xl,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    l.prayerGuideNote,
                    textAlign: TextAlign.center,
                    style: t.labelMedium,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<GuideHadith> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title),
        for (final h in items)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.l,
              vertical: 4,
            ),
            child: GuideHadithCard(h),
          ),
      ],
    );
  }
}

class GuideHadithCard extends StatefulWidget {
  const GuideHadithCard(this.h);
  final GuideHadith h;
  @override
  State<GuideHadithCard> createState() => GuideHadithCardState();
}

class GuideHadithCardState extends State<GuideHadithCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final h = widget.h;
    final book = ar ? h.bookNameAr : h.bookName;
    final claim = ar ? h.claimAr : h.claimEn;
    final english = Text(
      !_open && h.showEn.isNotEmpty ? h.showEn : h.english,
      maxLines: _open ? null : 3,
      overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
      style: AppType('en').reading(c, lang: 'en').copyWith(fontSize: 15),
    );
    final arabic = Text(
      !_open && h.showAr.isNotEmpty ? h.showAr : h.arabic,
      textDirection: TextDirection.rtl,
      maxLines: _open ? null : 3,
      overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: AppType.arabicDisplay,
        fontSize: 20,
        height: 1.9,
        color: c.ink,
      ),
    );
    return CreamCard(
      radius: 16,
      padding: const EdgeInsets.all(Space.m),
      onTap: () => setState(() => _open = !_open),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // What the Prophet \ufdfa did, in one plain line. Left out when the
          // builder wrote no line (the card then starts with its source).
          if (claim.isNotEmpty) ...[
            Text(
              claim,
              style: t.titleMedium!.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: Space.s),
            Divider(height: 1, color: c.line),
            const SizedBox(height: Space.s),
          ],
          Text(
            l.prayerGuideConfirms,
            style: t.labelMedium!.copyWith(color: c.accentText),
          ),
          const SizedBox(height: 2),
          Text(
            l.hadithRef(book, '${h.number}'),
            style: t.labelLarge!.copyWith(color: c.primary),
          ),
          const SizedBox(height: Space.xs),
          if (ar) ...[
            arabic,
            const SizedBox(height: Space.xs),
            if (_open) english,
          ] else ...[
            english,
            if (_open) ...[const SizedBox(height: Space.s), arabic],
          ],
          if (h.grades.isNotEmpty) ...[
            const SizedBox(height: Space.s),
            Wrap(
              spacing: Space.s,
              runSpacing: 4,
              children: [
                for (final g in h.grades)
                  StatusBadge(
                    '${g.grade}: ${g.by}',
                    icon: Icons.verified_outlined,
                  ),
              ],
            ),
          ],
          const SizedBox(height: Space.xs),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              _open ? l.prayerGuideLess : l.prayerGuideMore,
              style: t.labelMedium!.copyWith(color: c.primary),
            ),
          ),
        ],
      ),
    );
  }
}
