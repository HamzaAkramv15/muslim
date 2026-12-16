import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/prayer/prayer_tracker.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// A month of the private prayer log. Each day shows five small marks, one
/// per prayer marked. Days with nothing marked stay empty: no red, no
/// "missed", no streak. Tapping a day returns it to the Prayer page.
class PrayerHistoryScreen extends StatefulWidget {
  const PrayerHistoryScreen({
    super.key,
    required this.services,
    required this.today,
  });
  final AppServices services;

  /// The user's current date at their place (only the date part is used).
  final DateTime today;

  @override
  State<PrayerHistoryScreen> createState() => _PrayerHistoryScreenState();
}

class _PrayerHistoryScreenState extends State<PrayerHistoryScreen> {
  late DateTime _month = DateTime(widget.today.year, widget.today.month);
  late final _tracker = PrayerTracker(widget.services.db);

  bool get _isCurrent =>
      _month.year == widget.today.year && _month.month == widget.today.month;

  void _move(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final mat = MaterialLocalizations.of(context);
    final first = mat.firstDayOfWeekIndex; // 0 = Sunday
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final lead =
        (DateTime(_month.year, _month.month).weekday % 7 - first + 7) % 7;
    final todayDate = DateTime(
      widget.today.year,
      widget.today.month,
      widget.today.day,
    );
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.prayerHistoryTitle,
            back: true,
            // The same Al-Aqsa scene as the Home header (night version in dark).
            image: Theme.of(context).brightness == Brightness.dark
                ? 'assets/images/scenes/night_arch_crescent.webp'
                : 'assets/images/scenes/arch_sunset_plaza.webp',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s),
            child: Row(
              children: [
                IconButton(
                  tooltip: mat.previousPageTooltip,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _move(-1),
                ),
                Expanded(
                  child: Text(
                    latinDigits(DateFormat.yMMMM(locale).format(_month)),
                    textAlign: TextAlign.center,
                    style: t.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: mat.nextPageTooltip,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _isCurrent ? null : () => _move(1),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: Text(
                        mat.narrowWeekdays[(first + i) % 7],
                        style: t.labelMedium,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.s),
          StreamBuilder<Map<int, int>>(
            stream: _tracker.watchMonth(_month.year, _month.month),
            builder: (context, snap) {
              final marks = snap.data ?? const <int, int>{};
              final cells = lead + daysInMonth;
              final rows = (cells / 7).ceil();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                child: Column(
                  children: [
                    for (var r = 0; r < rows; r++)
                      Row(
                        children: [
                          for (var col = 0; col < 7; col++)
                            Expanded(
                              child: _cell(
                                context,
                                l,
                                r * 7 + col - lead + 1,
                                daysInMonth,
                                marks,
                                todayDate,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.l,
              Space.page,
              0,
            ),
            child: Text(
              '${l.prayerHistoryHint}\n${l.prayerMarkPrivate}',
              textAlign: TextAlign.center,
              style: t.labelMedium!.copyWith(color: c.quiet),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(
    BuildContext context,
    AppLocalizations l,
    int day,
    int daysInMonth,
    Map<int, int> marks,
    DateTime today,
  ) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 58);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final date = DateTime(_month.year, _month.month, day);
    final future = date.isAfter(today);
    final isToday = date == today;
    final n = (marks[day] ?? 0).clamp(0, 5);
    return Semantics(
      button: !future,
      label:
          '${latinDigits(DateFormat.MMMMd(Localizations.localeOf(context).toString()).format(date))}, '
          '${l.prayerHistoryDay(n)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: future ? null : () => Navigator.of(context).pop(date),
        child: Container(
          height: 58,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isToday ? Border.all(color: c.accent) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                latinDigits('$day'),
                style: t.bodyMedium!.copyWith(
                  color: future ? c.quiet.withValues(alpha: 0.5) : null,
                ),
              ),
              const SizedBox(height: 5),
              if (!future)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 5; i++)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < n ? c.primary : c.line,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
