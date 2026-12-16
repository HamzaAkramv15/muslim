import 'package:flutter/services.dart' show rootBundle;
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/calendar/hijri_date.dart';
import '../features/calendar/islamic_events.dart';
import '../l10n/app_localizations.dart';
import 'fasting_days_screen.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;
import 'labels.dart';

/// A month of the calculated (Umm al-Qura) Hijri calendar with the Gregorian
/// date under each day. Marks are only what the app can stand behind: the
/// events of `assets/data/islamic_events.json`, each with how well it is
/// backed (a hadith, a hadith for the event only, or observed by many with no
/// source checked). It never presents an unsourced date as sourced.
class HijriCalendarScreen extends StatefulWidget {
  const HijriCalendarScreen({
    super.key,
    required this.services,
    required this.today,
  });
  final AppServices services;

  /// The user's current date at their place.
  final DateTime today;

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  static const _minYear = 1360, _maxYear = 1500;
  late int _year, _month;
  late DateTime _selected;
  bool _eventsTab = false;
  final _loading = loadIslamicEvents(rootBundle);
  List<IslamicEvent> _events = const [];

  DateTime get _today =>
      DateTime(widget.today.year, widget.today.month, widget.today.day);

  @override
  void initState() {
    super.initState();
    _selected = _today;
    final h = hijriFor(_today);
    _year = h?.year ?? 1448;
    _month = h?.month ?? 1;
    _loading.then((d) {
      if (mounted) setState(() => _events = d);
    }, onError: (_) {});
  }

  bool get _isCurrent {
    final h = hijriFor(_today);
    return h != null && h.year == _year && h.month == _month;
  }

  bool _canMove(int by) {
    final m = _year * 12 + (_month - 1) + by;
    final y = m ~/ 12;
    return y >= _minYear && y <= _maxYear;
  }

  void _move(int by) {
    if (!_canMove(by)) return;
    final m = _year * 12 + (_month - 1) + by;
    setState(() {
      _year = m ~/ 12;
      _month = m % 12 + 1;
    });
  }

  void _goToday() {
    final h = hijriFor(_today);
    if (h == null) return;
    setState(() {
      _year = h.year;
      _month = h.month;
      _selected = _today;
    });
  }

  DateTime _gregorian(int day) {
    final g = HijriCalendar().hijriToGregorian(_year, _month, day);
    return DateTime(g.year, g.month, g.day);
  }

  List<IslamicEvent> _on(DateTime date) {
    final h = hijriFor(date);
    return h == null ? const [] : eventsOnDay(_events, h);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final locale = Localizations.localeOf(context).toString();
    final mat = MaterialLocalizations.of(context);
    final first = mat.firstDayOfWeekIndex; // 0 = Sunday
    final length = HijriCalendar().getDaysInMonth(_year, _month);
    final start = _gregorian(1);
    final lead = (start.weekday % 7 - first + 7) % 7;
    final end = _gregorian(length);
    final names = ar ? hijriMonthsAr : hijriMonthsEn;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final range = latinDigits(
      start.month == end.month
          ? DateFormat.yMMMM(locale).format(start)
          : '${DateFormat.yMMM(locale).format(start)} – '
                '${DateFormat.yMMM(locale).format(end)}',
    );
    final rows = ((lead + length) / 7).ceil();
    final selEvents = _on(_selected);
    final selHijri = hijriFor(_selected);
    final monthEvents = eventsOfMonth(_events, _month);
    final upcoming = upcomingEvents(_events, _today);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.calendarTitle,
            back: true,
            image: dark
                ? 'assets/images/scenes/night_arch_crescent.webp'
                : 'assets/images/scenes/arch_sunset_plaza.webp',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.m,
              Space.page,
              Space.xs,
            ),
            child: Row(
              children: [
                _pill(
                  l.calendarTabMonth,
                  !_eventsTab,
                  () => setState(() => _eventsTab = false),
                ),
                const SizedBox(width: Space.s),
                _pill(
                  l.calendarTabEvents,
                  _eventsTab,
                  () => setState(() => _eventsTab = true),
                ),
              ],
            ),
          ),
          if (_eventsTab)
            ..._eventsView(context, l, ar, locale, upcoming)
          else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.s),
              child: Row(
                children: [
                  IconButton(
                    tooltip: mat.previousPageTooltip,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _canMove(-1) ? () => _move(-1) : null,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '${names[_month - 1]} ${latinDigits('$_year')}',
                          textAlign: TextAlign.center,
                          style: t.titleMedium,
                        ),
                        Text(
                          range,
                          textAlign: TextAlign.center,
                          style: t.labelMedium!.copyWith(color: c.quiet),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: mat.nextPageTooltip,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _canMove(1) ? () => _move(1) : null,
                  ),
                ],
              ),
            ),
            if (!_isCurrent)
              Center(
                child: TextButton(
                  onPressed: _goToday,
                  child: Text(l.calendarToday),
                ),
              ),
            for (final e in monthEvents)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.page,
                  vertical: 2,
                ),
                child: Row(
                  children: [
                    Icon(Icons.bookmark_outline, size: 16, color: c.accentText),
                    const SizedBox(width: Space.xs),
                    Expanded(
                      child: Text(
                        latinDigits(ar ? e.titleAr : e.titleEn),
                        style: t.labelMedium!.copyWith(color: c.accentText),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: Space.xs),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.page),
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Center(
                        child: Text(
                          mat.narrowWeekdays[(first + i) % 7],
                          style: t.labelMedium!.copyWith(
                            color: (first + i) % 7 == 5 ? c.accentText : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.s),
            Padding(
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
                              r * 7 + col - lead + 1,
                              length,
                              ar,
                              (first + col) % 7 == 5,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                Space.s,
                Space.page,
                0,
              ),
              child: Text(
                l.calendarLegend,
                textAlign: TextAlign.center,
                style: t.labelSmall!.copyWith(color: c.quiet),
              ),
            ),
            SectionTitle(
              latinDigits(DateFormat.yMMMMEEEEd(locale).format(_selected)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                0,
                Space.page,
                Space.s,
              ),
              child: Text(
                selHijri == null
                    ? ''
                    : '${hijriLabel(selHijri, ar ? 'ar' : 'en').replaceAllMapped(RegExp(r'\d+'), (m) => latinDigits(m[0]!))} · ${l.hijriCalculated}',
                style: t.labelMedium!.copyWith(color: c.quiet),
              ),
            ),
            if (_selected.weekday == DateTime.friday)
              _line(context, Icons.mosque_outlined, l.calendarFriday),
            if (_selected.weekday == DateTime.monday)
              _line(
                context,
                Icons.nights_stay_outlined,
                l.calendarFastingMonday,
              ),
            for (final e in selEvents) _eventRow(context, l, e, ar),
            if (selEvents.isEmpty &&
                _selected.weekday != DateTime.friday &&
                _selected.weekday != DateTime.monday)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                child: Text(l.calendarNothing, style: t.bodyMedium),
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
              l.calendarNote,
              textAlign: TextAlign.center,
              style: t.labelMedium!.copyWith(color: c.quiet),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String label, bool selected, VoidCallback onTap) {
    final c = context.colors;
    return Material(
      color: selected ? c.primary : c.mist,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.xl,
            vertical: Space.s + 2,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge!
                .copyWith(color: selected ? c.onPrimary : c.primary),
          ),
        ),
      ),
    );
  }

  /// One short line per event; the note and the hadith open in a sheet so
  /// the page stays calm.
  Widget _eventRow(
    BuildContext context,
    AppLocalizations l,
    IslamicEvent e,
    bool ar,
  ) {
    final c = context.colors;
    final status = switch (e.status) {
      EventStatus.hadith => l.calendarStatusHadith,
      EventStatus.hadithEvent => l.calendarStatusHadithEvent,
      EventStatus.none => l.calendarStatusNone,
    };
    return HairlineRow(
      leading: Icon(
        e.status == EventStatus.none
            ? Icons.radio_button_unchecked
            : Icons.circle,
        size: 12,
        color: c.accent,
      ),
      title: latinDigits(ar ? e.titleAr : e.titleEn),
      subtitle: status,
      trailing: Icon(Icons.chevron_right, color: c.quiet),
      onTap: () => _showEvent(context, l, e, ar),
    );
  }

  void _showEvent(
    BuildContext context,
    AppLocalizations l,
    IslamicEvent e,
    bool ar,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.only(bottom: Space.xl),
          children: [_eventCard(ctx, l, e, ar)],
        ),
      ),
    );
  }

  List<Widget> _eventsView(
    BuildContext context,
    AppLocalizations l,
    bool ar,
    String locale,
    List<(DateTime, IslamicEvent)> upcoming,
  ) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final names = ar ? hijriMonthsAr : hijriMonthsEn;
    return [
      if (upcoming.isNotEmpty) ...[
        SectionTitle(l.calendarUpcoming),
        for (final (date, e) in upcoming)
          HairlineRow(
            leading: Icon(
              e.status == EventStatus.none
                  ? Icons.radio_button_unchecked
                  : Icons.circle,
              size: 12,
              color: c.accent,
            ),
            title: latinDigits(ar ? e.titleAr : e.titleEn),
            subtitle: latinDigits(DateFormat.yMMMEd(locale).format(date)),
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () {
              final h = hijriFor(date);
              if (h == null) return;
              setState(() {
                _year = h.year;
                _month = h.month;
                _selected = date;
                _eventsTab = false;
              });
            },
          ),
      ],
      SectionTitle(l.calendarAllEvents),
      for (var m = 1; m <= 12; m++)
        if (_events.any((e) => !e.monthly && e.onMonth(m))) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.m,
              Space.page,
              2,
            ),
            child: Text(
              names[m - 1],
              style: t.labelLarge!.copyWith(color: c.accentText),
            ),
          ),
          for (final e in _events.where((e) => !e.monthly && e.onMonth(m)))
            _eventRow(context, l, e, ar),
        ],
      HairlineRow(
        title: l.calendarFastingLink,
        trailing: Icon(Icons.chevron_right, color: c.quiet),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                FastingDaysScreen(services: widget.services, today: _today),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.l, Space.page, 0),
        child: Text(
          l.calendarNote,
          textAlign: TextAlign.center,
          style: t.labelMedium!.copyWith(color: c.quiet),
        ),
      ),
    ];
  }

  Widget _eventCard(
    BuildContext context,
    AppLocalizations l,
    IslamicEvent e,
    bool ar,
  ) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final status = switch (e.status) {
      EventStatus.hadith => l.calendarStatusHadith,
      EventStatus.hadithEvent => l.calendarStatusHadithEvent,
      EventStatus.none => l.calendarStatusNone,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Icon(
                  e.status == EventStatus.none
                      ? Icons.radio_button_unchecked
                      : Icons.circle,
                  size: 12,
                  color: c.accent,
                ),
              ),
              const SizedBox(width: Space.s),
              Expanded(
                child: Text(
                  latinDigits(ar ? e.titleAr : e.titleEn),
                  style: t.titleMedium!.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: Space.l,
              top: 2,
              bottom: Space.xs,
            ),
            child: Text(
              status,
              style: t.labelMedium!.copyWith(color: c.accentText),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: Space.l,
              bottom: Space.xs,
            ),
            child: Text(
              latinDigits(ar ? e.noteAr : e.noteEn),
              style: t.bodyMedium,
            ),
          ),
          for (final h in e.hadith)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: GuideHadithCard(h),
            ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, IconData icon, String text) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.page,
        vertical: Space.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: c.accentText),
          const SizedBox(width: Space.s),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _cell(
    BuildContext context,
    int day,
    int length,
    bool ar,
    bool friday,
  ) {
    if (day < 1 || day > length) return const SizedBox(height: 60);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final date = _gregorian(day);
    final isToday = date == _today;
    final sel = date == _selected;
    final ev = _on(date);
    final eid = ev.any((e) => e.id == 'eid_fitr' || e.id == 'eid_adha');
    final hajj = ev.any((e) => e.kind == EventKind.hajj);
    final sourced = ev.any((e) => e.status != EventStatus.none);
    final unsourced = ev.any((e) => e.status == EventStatus.none);
    final onFill = sel ? c.onPrimary : null;
    final dot = sel ? c.onPrimary : c.accent;
    return Semantics(
      button: true,
      selected: sel,
      label:
          '${latinDigits(DateFormat.MMMMEEEEd(locale).format(date))}, '
          '${latinDigits('$day')} ${(ar ? hijriMonthsAr : hijriMonthsEn)[_month - 1]}'
          '${ev.isEmpty ? '' : ', ${ev.map((e) => latinDigits(ar ? e.titleAr : e.titleEn)).join(', ')}'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _selected = date),
        child: Container(
          height: 60,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: sel
                ? c.primary
                : eid
                ? c.accent.withValues(alpha: 0.25)
                : hajj
                ? c.primary.withValues(alpha: 0.14)
                : friday
                ? c.mist.withValues(alpha: 0.6)
                : null,
            border: isToday && !sel ? Border.all(color: c.accent) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                latinDigits('$day'),
                style: t.titleSmall!.copyWith(color: onFill),
              ),
              Text(
                latinDigits('${date.day}'),
                style: t.labelSmall!.copyWith(
                  color: sel ? c.onPrimary.withValues(alpha: 0.8) : c.quiet,
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 6,
                child: ev.isEmpty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (sourced) _dot(dot, filled: true),
                          if (unsourced) _dot(dot, filled: false),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color, {required bool filled}) => Container(
    width: 6,
    height: 6,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: filled ? color : null,
      border: filled ? null : Border.all(color: color, width: 1.2),
    ),
  );
}
