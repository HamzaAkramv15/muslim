import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

const obligatory = [
  Prayer.fajr,
  Prayer.dhuhr,
  Prayer.asr,
  Prayer.maghrib,
  Prayer.isha,
];

/// Index 0..4 of the next obligatory prayer for the five-mark timeline.
int? motifIndex(Prayer? next) {
  final i = obligatory.indexOf(next ?? Prayer.sunrise);
  return i < 0 ? null : i;
}

String _hm(BuildContext context, DateTime t) => timeLabel(context, t);

/// The prayer overview: the one bold element on Home and Prayer. A forest
/// band that bleeds off the leading edge, with the next prayer set large and
/// the day drawn to scale beneath it. One star fragment sits at the far edge.
class PrayerPanel extends StatelessWidget {
  const PrayerPanel({
    super.key,
    required this.next,
    required this.today,
    required this.nowUtc,
    required this.placeName,
    required this.methodName,
    this.onTap,
  });
  final ScheduleEntry next;
  final DaySchedule today;
  final DateTime nowUtc;
  final String placeName;
  final String methodName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final remaining = next.utc.difference(nowUtc);
    final h = remaining.inHours;
    final m = remaining.inMinutes % 60;
    final entries = [...today.entries]..sort((a, b) => a.utc.compareTo(b.utc));
    final nowLocal = tz.TZDateTime.from(nowUtc, next.local.location);
    final marks = [
      for (final e in entries)
        DayMark(
          name: prayerLabelOn(contentL(context), e.prayer, e.local),
          timeLabel: _hm(context, e.local),
          minutes: e.local.hour * 60.0 + e.local.minute,
          isNext: e.prayer == next.prayer && e.utc == next.utc,
          isSunrise: e.prayer == Prayer.sunrise,
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Material(
        color: c.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: c.accent.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Image.asset(
                    'assets/images/scenes/arch_night_lanterns.webp',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, 0.2),
                  ),
                ),
              ),
              Positioned.fill(
                child: ColoredBox(
                  color: const Color(0xFF10231A).withValues(alpha: 0.80),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  Space.page,
                  Space.xl,
                  Space.xl,
                  Space.l,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.nextPrayer,
                      style: type.margin(c, color: c.onPanelQuiet),
                    ),
                    const SizedBox(height: Space.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              prayerLabelOn(
                                contentL(context),
                                next.prayer,
                                next.local,
                              ),
                              style: type.editorialTitle(
                                c,
                                color: c.onPanel,
                                size: 46,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.m),
                        // 12-hour times are longer; scale down instead of overflowing.
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              _hm(context, next.local),
                              textDirection: ui.TextDirection.ltr,
                              style: type.numeralLarge(c, c.onPanel),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      h == 0
                          ? l.timeRemainingMinutes(m)
                          : l.timeRemaining(h, m),
                      style: type.editorialDeck(c, color: c.onPanelQuiet),
                    ),
                    const SizedBox(height: Space.l),
                    DayLine(
                      marks: marks,
                      nowMinutes: nowLocal.hour * 60.0 + nowLocal.minute,
                      ink: c.onPanel,
                      quiet: c.onPanelQuiet,
                      accent: c.accent,
                    ),
                    const SizedBox(height: Space.s),
                    Text(
                      '$placeName, ${l.methodLabel(methodName)}',
                      style: type.margin(c, color: c.onPanelQuiet),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Band shown before a place or method is chosen. Nothing is guessed.
class SetupPanel extends StatelessWidget {
  const SetupPanel({
    super.key,
    required this.title,
    required this.body,
    required this.onTap,
  });
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Material(
        color: c.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: c.accent.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: StarField(
                  color: c.panelPattern.withValues(alpha: 0.55),
                  cell: 78,
                  radius: 0.5,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  Space.page,
                  Space.xl,
                  Space.xl,
                  Space.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.editorialTitle(c, color: c.onPanel, size: 32),
                    ),
                    const SizedBox(height: Space.s),
                    Text(
                      body,
                      style: type.editorialDeck(c, color: c.onPanelQuiet),
                    ),
                    const SizedBox(height: Space.xl),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.xl,
                        vertical: Space.m,
                      ),
                      decoration: BoxDecoration(
                        color: c.onPanel,
                        borderRadius: BorderRadius.circular(Radii.pill),
                      ),
                      child: Text(
                        l.chooseAction,
                        style: Theme.of(context).textTheme.labelLarge!
                            .copyWith(color: c.panel),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The day's six times as a quiet list. The next prayer is marked with the
/// accent tick and a soft background.
class PrayerDayList extends StatelessWidget {
  const PrayerDayList({
    super.key,
    required this.schedule,
    this.highlight,
    this.done = const {},
    this.onToggle,
    this.onOpen,
  });
  final DaySchedule schedule;
  final Prayer? highlight;

  /// Prayers the user has marked as prayed on this day (private).
  final Set<Prayer> done;
  final void Function(Prayer)? onToggle;

  /// Opens the guide for a prayer (sunnah, what the Prophet recited).
  final void Function(Prayer)? onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (i, p) in Prayer.values.indexed)
          Builder(
            builder: (context) {
              final e = schedule.entries
                  .where((e) => e.prayer == p)
                  .firstOrNull;
              final hi = p == highlight;
              return cascade(
                i,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.l,
                    vertical: 3,
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onOpen == null || p == Prayer.sunrise
                        ? null
                        : () => onOpen!(p),
                    child: Container(
                      decoration: BoxDecoration(
                        color: hi ? c.mist : c.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: hi ? c.accent : c.line),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: Space.m,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 3,
                            height: hi ? 22 : 12,
                            margin: const EdgeInsetsDirectional.only(
                              end: Space.l,
                            ),
                            decoration: BoxDecoration(
                              color: hi ? c.accent : c.line,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              prayerLabelOn(
                                contentL(context),
                                p,
                                schedule.entries.firstOrNull?.local,
                              ),
                              style: t.titleMedium!.copyWith(
                                fontSize: 17,
                                color: p == Prayer.sunrise ? c.quiet : c.ink,
                                fontWeight: hi
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (e == null)
                            Text(
                              l.unavailableTime,
                              style: t.bodySmall!.copyWith(color: c.error),
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _hm(context, e.local),
                                  textDirection: ui.TextDirection.ltr,
                                  style: TextStyle(
                                    fontFamily: AppType.ui,
                                    fontSize: 18,
                                    color: c.ink,
                                    fontWeight: hi
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (e.estimatedBy != null)
                                  Text(
                                    l.estimatedTime,
                                    style: t.labelSmall!.copyWith(
                                      color: c.accentText,
                                    ),
                                  ),
                              ],
                            ),
                          if (onToggle != null &&
                              obligatory.contains(p) &&
                              e != null)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: Space.m,
                              ),
                              child: _MarkButton(
                                done: done.contains(p),
                                label: l.prayerMarkLabel(
                                  prayerLabelOn(
                                    contentL(context),
                                    p,
                                    schedule.entries.firstOrNull?.local,
                                  ),
                                ),
                                onTap: () => onToggle!(p),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Round tick the user taps to note that they prayed. Quiet when empty, gold
/// when marked; there is no "missed" look.
class _MarkButton extends StatelessWidget {
  const _MarkButton({
    required this.done,
    required this.label,
    required this.onTap,
  });
  final bool done;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      checked: done,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: motion(context, Motion.quick),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? c.accent : Colors.transparent,
                border: Border.all(
                  color: done ? c.accent : c.quiet.withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: done
                  ? Icon(Icons.check, size: 16, color: c.onPrimary)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
