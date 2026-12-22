import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/calendar/hijri_date.dart';
import '../features/jumuah/jumuah_data.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;

/// Everything about Friday in one place: a greeting, the calculated midday
/// time shown as Jumu'ah, a private checklist, the Quran verse and the hadith,
/// each with its source. It rules on nothing.
class JumuahScreen extends StatefulWidget {
  const JumuahScreen({super.key, required this.services, required this.today});
  final AppServices services;

  /// The user's current date at their place.
  final DateTime today;

  @override
  State<JumuahScreen> createState() => _JumuahScreenState();
}

class _JumuahScreenState extends State<JumuahScreen> {
  final _data = loadJumuah(rootBundle);
  late final String _day = JumuahChecklistDay.key(widget.today);
  JumuahChecklist? _check;

  @override
  void initState() {
    super.initState();
    JumuahChecklist.load(_day).then((c) {
      if (mounted) setState(() => _check = c);
    });
  }

  String? _time(BuildContext context) {
    final s = widget.services.settings.value;
    if (s.place == null || s.method == null) return null;
    final d = widget.today;
    final sched = scheduleFor(
      place: s.place!,
      year: d.year,
      month: d.month,
      day: d.day,
      method: s.method!,
      asr: s.asr,
      isRamadan: isRamadanOn(d),
    );
    final e = sched.entries.where((e) => e.prayer == Prayer.dhuhr).firstOrNull;
    return e == null ? null : latinDigits(timeLabel(context, e.local));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final isFriday = widget.today.weekday == DateTime.friday;
    final time = _time(context);
    return Scaffold(
      body: FutureBuilder<JumuahGuide>(
        future: _data,
        builder: (context, snap) {
          final g = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: isFriday ? l.jumuahMubarak : l.jumuahTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/night_arch_crescent.webp'
                    : 'assets/images/scenes/courtyard_arch_mosque.webp',
              ),
              if (time != null)
                HairlineRow(
                  leading: Icon(Icons.access_time, color: c.primary),
                  title: l.jumuahTimeTitle(time),
                  subtitle: l.jumuahTimeNote,
                ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (g == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                if (isFriday && _check != null) ...[
                  SectionTitle(l.jumuahChecklist),
                  for (final id in JumuahChecklist.items)
                    CheckboxListTile(
                      value: _check!.done.contains(id),
                      onChanged: (_) async {
                        await _check!.toggle(id);
                        if (mounted) setState(() {});
                      },
                      title: Text(_title(g, id, ar), style: t.bodyMedium),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.page),
                    child: Text(l.jumuahChecklistNote, style: t.labelMedium),
                  ),
                ],
                SectionTitle(l.jumuahVerseTitle),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l),
                  child: CreamCard(
                    padding: const EdgeInsets.all(Space.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final a in g.verse.ayat) ...[
                          Text(
                            a.ar,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: AppType.quran,
                              fontSize: 22,
                              height: 1.9,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: Space.xs),
                          Text(a.en, style: t.bodyMedium),
                          const SizedBox(height: Space.m),
                        ],
                        Text(l.jumuahVerseCredit, style: t.labelMedium),
                      ],
                    ),
                  ),
                ),
                for (final s in g.sections) ...[
                  SectionTitle(ar ? s.titleAr : s.titleEn),
                  for (final h in s.hadith)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: Space.xs,
                      ),
                      child: GuideHadithCard(h),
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
                    l.jumuahNote,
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

  String _title(JumuahGuide g, String id, bool ar) {
    final s = g.sections.firstWhere((s) => s.id == id);
    return ar ? s.titleAr : s.titleEn;
  }
}

/// yyyy-mm-dd for a date (kept apart so tests can use it).
class JumuahChecklistDay {
  static String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// Home card on a Friday: the greeting and a way in. Shown only on Friday.
class JumuahCard extends StatelessWidget {
  const JumuahCard({super.key, required this.services, required this.today});
  final AppServices services;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    if (today.weekday != DateTime.friday) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.m),
      child: CreamCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => JumuahScreen(services: services, today: today),
          ),
        ),
        padding: const EdgeInsets.all(Space.l),
        child: Row(
          children: [
            Icon(Icons.mosque_outlined, color: c.primary, size: 32),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.jumuahMubarak, style: t.titleLarge),
                  Text(l.jumuahCardHint, style: t.bodyMedium),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: c.quiet),
          ],
        ),
      ),
    );
  }
}
