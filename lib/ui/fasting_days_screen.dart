import 'package:intl/intl.dart' show DateFormat;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/calendar/hijri_date.dart';
import '../features/prayer/fasting_days.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;

/// Voluntary fasting days that a hadith names, each with the hadith that
/// confirms it. Nothing is said without a hadith behind it, and what could not
/// be sourced (which three days of a month, the dates of the Eids) is stated
/// as not sourced rather than guessed.
class FastingDaysScreen extends StatefulWidget {
  const FastingDaysScreen({
    super.key,
    required this.services,
    required this.today,
  });
  final AppServices services;

  /// The user's current date at their place.
  final DateTime today;

  @override
  State<FastingDaysScreen> createState() => _FastingDaysScreenState();
}

class _FastingDaysScreenState extends State<FastingDaysScreen> {
  DateTime get today => widget.today;
  final _days = loadFastingDays(rootBundle);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: FutureBuilder<List<FastingDay>>(
        future: _days,
        builder: (context, snap) {
          final days = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: l.fastingDaysTitle,
                back: true,
                image: Theme.of(context).brightness == Brightness.dark
                    ? 'assets/images/scenes/night_arch_crescent.webp'
                    : 'assets/images/scenes/arch_sunset_plaza.webp',
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (days == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                for (final d in days) _day(context, l, d),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.xl,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    l.fastingDaysNote,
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

  Widget _day(BuildContext context, AppLocalizations l, FastingDay d) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final locale = Localizations.localeOf(context).toString();
    String? when;
    switch (d.kind) {
      case FastingKind.weekday:
        final next = nextOccurrence(d, today)!;
        when =
            '${l.fastingEveryMonday}. ${l.fastingNext(latinDigits(DateFormat.yMMMEd(locale).format(next)))}';
      case FastingKind.hijri:
        final next = nextOccurrence(d, today);
        final names = ar ? hijriMonthsAr : hijriMonthsEn;
        if (d.hijriDay == null) {
          when = l.fastingMonth(names[d.hijriMonth! - 1]);
        } else if (next != null) {
          final h = hijriFor(next);
          when =
              '${latinDigits('${d.hijriDay}')} ${names[d.hijriMonth! - 1]}. '
              '${l.fastingNext(latinDigits(DateFormat.yMMMEd(locale).format(next)))}'
              '${h == null ? '' : ' · ${latinDigits('${h.year}')}'} (${l.hijriCalculated})';
        }
      case FastingKind.monthly:
        when = l.fastingMonthlyNote;
      case FastingKind.pattern:
        when = l.fastingPatternNote;
      case FastingKind.eid:
        when = l.fastingEidNote;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(ar ? d.titleAr : d.titleEn),
        if (when != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              0,
              Space.page,
              Space.s,
            ),
            child: Text(when, style: t.labelMedium!.copyWith(color: c.quiet)),
          ),
        for (final h in d.hadith)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.l,
              vertical: 4,
            ),
            child: GuideHadithCard(h),
          ),
        if (d.dateSource.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.s,
              Space.page,
              2,
            ),
            child: Text(l.fastingDateFrom, style: t.labelMedium),
          ),
          for (final h in d.dateSource)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.l,
                vertical: 4,
              ),
              child: GuideHadithCard(h),
            ),
        ],
      ],
    );
  }
}
