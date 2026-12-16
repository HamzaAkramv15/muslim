import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/theme.dart';
import '../features/adhkar/adhkar.dart';
import '../l10n/app_localizations.dart';
import 'adhkar_screen.dart';
import 'labels.dart';

/// Home card: one sourced dhikr for the day (and, on Fridays, a second card
/// with the Friday hadith). The pick is a plain rotation and is labelled as
/// not yet reviewed.
class DhikrDayCard extends StatefulWidget {
  const DhikrDayCard({super.key, required this.services, required this.today});
  final AppServices services;
  final DateTime today;

  @override
  State<DhikrDayCard> createState() => _DhikrDayCardState();
}

class _DhikrDayCardState extends State<DhikrDayCard> {
  late final Future<List<AdhkarCategory>> _data = loadAdhkar(rootBundle);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AdhkarCategory>>(
      future: _data,
      builder: (context, snap) {
        final cats = snap.data;
        if (cats == null) return const SizedBox.shrink();
        final l = AppLocalizations.of(context);
        final d = dhikrOfTheDay(adhkarPool(cats), widget.today);
        final friday = widget.today.weekday == DateTime.friday
            ? cats.where((c) => c.id == 'friday').firstOrNull
            : null;
        return Column(
          children: [
            _card(
              context,
              title: l.sunnahOfDayTitle,
              items: [d],
              note: sunnahOfDayReviewed ? null : l.sunnahOfDayNote,
              cats: cats,
              highlightId: d.id,
            ),
            if (friday != null) ...[
              const SizedBox(height: Space.m),
              _card(
                context,
                title: l.sunnahFridayTitle,
                items: friday.items,
                note: l.sunnahFridayNote,
                cats: cats,
                categoryId: 'friday',
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _card(
    BuildContext context, {
    required String title,
    required List<Dhikr> items,
    required String? note,
    required List<AdhkarCategory> cats,
    String? highlightId,
    String? categoryId,
  }) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: CreamCard(
        // Straight to the dhikr itself, in its own section.
        onTap: () {
          final cat = cats.firstWhere(
            (c) => categoryId != null
                ? c.id == categoryId
                : c.items.any((d) => d.id == highlightId),
            orElse: () => cats.first,
          );
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AdhkarCategoryScreen(
                services: widget.services,
                category: cat,
                all: cats,
                today: widget.today,
                highlightId: highlightId,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: t.labelLarge!.copyWith(color: c.accentText)),
            for (final d in items) ...[
              const SizedBox(height: Space.s),
              Text(
                ar ? d.hadith.claimAr : d.hadith.claimEn,
                style: t.titleMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              if (d.hadith.showAr.isNotEmpty) ...[
                const SizedBox(height: Space.xs),
                Text(
                  d.hadith.showAr,
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppType.arabicDisplay,
                    fontSize: 20,
                    height: 1.9,
                    color: c.ink,
                  ),
                ),
              ],
              const SizedBox(height: 2),
              Text(
                l.hadithRef(
                  ar ? d.hadith.bookNameAr : d.hadith.bookName,
                  '${d.hadith.number}',
                ),
                style: t.labelMedium!.copyWith(color: c.primary),
              ),
            ],
            if (note != null) ...[
              const SizedBox(height: Space.s),
              Text(note, style: t.labelMedium!.copyWith(color: c.quiet)),
            ],
          ],
        ),
      ),
    );
  }
}
