import 'package:material_ui/material_ui.dart';

import '../core/design/theme.dart';
import '../features/prayer/fast_tracker.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// Shown on the Prayer page for days in Ramadan (calculated Hijri calendar).
/// It only restates the Fajr and Maghrib times already on the page and keeps a
/// private "fasted" mark. No rulings, no streaks.
class RamadanCard extends StatelessWidget {
  const RamadanCard({
    super.key,
    required this.schedule,
    required this.hijriDay,
    required this.tracker,
    required this.day,
    required this.ramadanFirst,
    required this.ramadanLast,
  });
  final DaySchedule schedule;
  final int hijriDay;
  final FastTracker tracker;

  /// Day keys (yyyy-mm-dd): the shown day, and the first and last day of this
  /// Ramadan (the count of marks is taken between them).
  final String day, ramadanFirst, ramadanLast;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    String time(Prayer p) {
      final e = schedule.entries.where((e) => e.prayer == p).firstOrNull;
      return e == null ? '-' : timeLabel(context, e.local);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, 0),
      child: CreamCard(
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.ramadanTitle, style: t.titleLarge),
            Text(
              l.ramadanDay(hijriDay),
              style: t.labelMedium!.copyWith(color: c.quiet),
            ),
            const SizedBox(height: Space.m),
            Row(
              children: [
                _time(context, l.ramadanSuhoorEnds, time(Prayer.fajr)),
                _time(context, l.ramadanIftar, time(Prayer.maghrib)),
              ],
            ),
            const SizedBox(height: Space.s),
            StreamBuilder<bool>(
              stream: tracker.watchDay(day),
              builder: (context, snap) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.ramadanFastedToday, style: t.titleMedium),
                value: snap.data ?? false,
                onChanged: (_) => tracker.toggle(day),
              ),
            ),
            StreamBuilder<int>(
              stream: tracker.watchCount(ramadanFirst, ramadanLast),
              builder: (context, snap) => Text(
                l.ramadanFastedCount(snap.data ?? 0),
                style: t.labelMedium,
              ),
            ),
            const SizedBox(height: Space.s),
            Text(l.ramadanNote, style: t.labelMedium!.copyWith(color: c.quiet)),
          ],
        ),
      ),
    );
  }

  Widget _time(BuildContext context, String label, String value) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(label, style: t.labelMedium),
          const SizedBox(height: 2),
          Text(latinDigits(value), style: t.headlineSmall),
        ],
      ),
    );
  }
}
