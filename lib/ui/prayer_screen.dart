import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../core/time/timezones.dart';
import '../features/calendar/hijri_date.dart';
import '../features/prayer/prayer_tracker.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'location_picker.dart';
import 'method_picker.dart';
import 'prayer_guide_screen.dart';
import 'adhkar_screen.dart';
import 'fasting_days_screen.dart';
import 'hijri_calendar_screen.dart';
import 'prayer_history_screen.dart';
import 'ramadan_card.dart';
import '../features/prayer/fast_tracker.dart';
import 'prayer_widgets.dart';
import 'qibla_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  int _dayOffset = 0;

  static String _key(DateTime d) =>
      PrayerTracker.dayKey(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    widget.services.settings.addListener(_changed);
  }

  /// Tabs stay alive behind each other. A hidden tab ignores changes (reading
  /// position, alerts, ...) and redraws when it is shown again, so scrolling
  /// the Quran never redraws Home and Prayer in the background.
  void _changed() {
    if (mounted && TickerMode.of(context)) setState(() {});
  }

  @override
  void dispose() {
    widget.services.settings.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    TickerMode.of(context); // shown again => redraw with the latest values
    final l = AppLocalizations.of(context);
    final svc = widget.services;
    final s = svc.settings.value;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final children = <Widget>[
      PageHeader(
        title: l.navPrayer,
        image: 'assets/images/scenes/courtyard_arch_mosque.webp',
        actions: [
          IconButton(
            tooltip: l.searchTitle,
            icon: const Icon(Icons.search),
            onPressed: () => openSearch(context, svc),
          ),
        ],
      ),
    ];
    if (s.place == null) {
      children.add(
        SetupPanel(
          title: l.chooseLocation,
          body: l.chooseLocationHint,
          onTap: () => pickLocation(context, svc),
        ),
      );
    } else if (s.method == null) {
      children.add(
        SetupPanel(
          title: l.chooseMethod,
          body: l.chooseMethodHint,
          onTap: () => pickMethod(context, svc),
        ),
      );
    } else {
      final place = s.place!;
      final nowUtc = svc.now().toUtc();
      final loc = locationFor(place.timeZone);
      final base = tz.TZDateTime.from(nowUtc, loc);
      final day = DateTime(base.year, base.month, base.day + _dayOffset);
      final sched = scheduleFor(
        place: place,
        year: day.year,
        month: day.month,
        day: day.day,
        method: s.method!,
        asr: s.asr,
        isRamadan: isRamadanOn(day),
      );
      final todaySched = scheduleFor(
        place: place,
        year: base.year,
        month: base.month,
        day: base.day,
        method: s.method!,
        asr: s.asr,
        isRamadan: isRamadanOn(base),
      );
      final tracker = PrayerTracker(svc.db);
      final dayKey = PrayerTracker.dayKey(day.year, day.month, day.day);
      final next = nextPrayer(
        place: place,
        method: s.method!,
        nowUtc: nowUtc,
        asr: s.asr,
        isRamadan: isRamadanOn(base),
      );
      children.addAll([
        PrayerPanel(
          next: next,
          today: todaySched,
          nowUtc: nowUtc,
          placeName: place.name,
          methodName: methodName(l, s.method!.id),
        ),
        if (hijriFor(day) case final h? when h.month == 9)
          RamadanCard(
            schedule: sched,
            hijriDay: h.day,
            tracker: FastTracker(svc.db),
            day: dayKey,
            ramadanFirst: _key(day.subtract(Duration(days: h.day - 1))),
            ramadanLast: _key(day.add(Duration(days: 30 - h.day))),
          ),
        const SizedBox(height: Space.xl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.s),
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).previousPageTooltip,
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() => _dayOffset--),
              ),
              Expanded(
                child: Text(
                  latinDigits(DateFormat.yMMMMEEEEd(locale).format(day)),
                  textAlign: TextAlign.center,
                  style: t.titleMedium,
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(() => _dayOffset++),
              ),
            ],
          ),
        ),
        StreamBuilder<Set<Prayer>>(
          stream: tracker.watchDay(dayKey),
          builder: (context, snap) {
            final done = snap.data ?? const <Prayer>{};
            return Column(
              children: [
                PrayerDayList(
                  schedule: sched,
                  highlight: _dayOffset == 0 ? next.prayer : null,
                  done: done,
                  onToggle: (p) => tracker.toggle(dayKey, p),
                  onOpen: (p) => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PrayerGuideScreen(prayer: p),
                    ),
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
                    '${l.prayerMarkedCount(done.length)}. ${l.prayerMarkPrivate}',
                    textAlign: TextAlign.center,
                    style: t.labelMedium,
                  ),
                ),
              ],
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.page,
            Space.m,
            Space.page,
            Space.s,
          ),
          child: Text(
            '${place.timeZone}\n'
            '${s.method!.ramadanIshaExtraMinutes > 0 ? '${l.ramadanIshaNote}\n' : ''}'
            '${l.roundingNote}',
            style: t.labelMedium,
          ),
        ),
        const SizedBox(height: Space.l),
        HairlineRow(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 56,
              height: 40,
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/images/scenes/kaaba_illustration.webp',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          title: l.qiblaTitle,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => QiblaScreen(place: place, compass: svc.compass),
            ),
          ),
        ),
        HairlineRow(
          title: l.prayerHistoryTitle,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () async {
            final picked = await Navigator.of(context).push<DateTime>(
              MaterialPageRoute(
                builder: (_) => PrayerHistoryScreen(
                  services: svc,
                  today: DateTime(base.year, base.month, base.day),
                ),
              ),
            );
            if (picked != null && mounted) {
              setState(
                () => _dayOffset =
                    DateTime.utc(picked.year, picked.month, picked.day)
                        .difference(
                          DateTime.utc(base.year, base.month, base.day),
                        )
                        .inDays,
              );
            }
          },
        ),
        HairlineRow(
          title: l.worshipTitle,
          subtitle: l.worshipRowHint,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const WorshipGuidesScreen()),
          ),
        ),
        HairlineRow(
          title: l.adhkarTitle,
          subtitle: l.adhkarRowHint,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AdhkarScreen(
                services: svc,
                today: DateTime(base.year, base.month, base.day),
              ),
            ),
          ),
        ),
        HairlineRow(
          title: l.calendarTitle,
          subtitle: l.calendarRowHint,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => HijriCalendarScreen(
                services: svc,
                today: DateTime(base.year, base.month, base.day),
              ),
            ),
          ),
        ),
        HairlineRow(
          title: l.fastingDaysTitle,
          subtitle: l.fastingDaysRowHint,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => FastingDaysScreen(
                services: svc,
                today: DateTime(base.year, base.month, base.day),
              ),
            ),
          ),
        ),
        HairlineRow(
          title: l.prayerAlertsRow,
          subtitle: l.prayerAlertsRowHint,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => openSettings(context, svc),
        ),
        HairlineRow(
          title: l.methodSetting,
          subtitle: methodName(l, s.method!.id),
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => pickMethod(context, svc),
        ),
        HairlineRow(
          title: l.locationLabel,
          subtitle: place.name,
          trailing: Text(
            l.changeLocation,
            style: t.labelLarge!.copyWith(color: c.primary),
          ),
          onTap: () => pickLocation(context, svc),
          last: true,
        ),
      ]);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.huge),
      children: children,
    );
  }
}
