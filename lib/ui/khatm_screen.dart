import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/calendar/hijri_date.dart';
import '../features/khatm/khatm_plan.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'full_quran_screen.dart';
import 'reader_screen.dart';

/// Reading plan: equal daily portions of the whole Quran over a number of
/// days the user picks. It only divides the real ayah counts.
class KhatmScreen extends StatefulWidget {
  const KhatmScreen({super.key, required this.services, this.today});
  final AppServices services;

  /// Injected in tests (yyyy-mm-dd); the device date otherwise.
  final String? today;

  @override
  State<KhatmScreen> createState() => _KhatmScreenState();
}

class _KhatmScreenState extends State<KhatmScreen> {
  KhatmPlan? _plan;
  bool _loaded = false;
  int _choice = 30;

  // Setup choices.
  bool _byTime = false;
  int _minutes = 20;
  double _pace = 5;
  SplitMode _split = SplitMode.single;
  final List<int> _custom = [];
  bool _byLength = false;

  late final List<int> _counts = [
    for (final s in widget.services.surahs) s.ayat,
  ];

  /// Letters in each ayah, in reading order (for "even by length of text").
  late final List<int> _weights = [
    for (final a in widget.services.quran) a.text.length,
  ];

  static const _totalAyat = 6236;

  int get _setupDays => _byTime
      ? KhatmPlan.daysForMinutes(
          totalAyat: _totalAyat,
          minutesPerDay: _minutes,
          ayatPerMinute: _pace,
        )
      : _choice;

  String get _today {
    if (widget.today != null) return widget.today!;
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    KhatmPlan.load().then((p) {
      if (mounted)
        setState(() {
          _plan = p;
          _loaded = true;
        });
    });
  }

  String _ref(int s, int a) =>
      verseRef(context, widget.services.surahs[s - 1], a);

  String _rangeText(AppLocalizations l, AyahRange r) =>
      l.khatmRange(_ref(r.fromSurah, r.fromAyah), _ref(r.toSurah, r.toAyah));

  void _openFull(AyahRange r) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => FullQuranScreen(
        services: widget.services,
        startAt: (r.fromSurah, r.fromAyah),
      ),
    ),
  );

  void _open(AyahRange r) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ReaderScreen(
        services: widget.services,
        surah: r.fromSurah,
        initialAyah: r.fromAyah,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: Space.huge),
              children: [
                PageHeader(
                  title: l.khatmTitle,
                  back: true,
                  image: 'assets/images/scenes/library_interior.webp',
                ),
                if (_plan == null) ..._setup(l, c, t) else ..._plan_(l, c, t),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.xl,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    l.khatmNote,
                    textAlign: TextAlign.center,
                    style: t.labelMedium,
                  ),
                ),
              ],
            ),
    );
  }

  String _hm(int minutes) => latinDigits(
    timeLabel(context, DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60)),
  );

  Future<void> _addTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 6, minute: 0),
    );
    if (t == null || !mounted) return;
    final m = t.hour * 60 + t.minute;
    if (!_custom.contains(m) && _custom.length < 6) {
      setState(
        () => _custom
          ..add(m)
          ..sort(),
      );
    }
  }

  /// The sittings of one day: when each starts and the part it covers.
  /// Prayer times come from the user's place and method; without them the
  /// day stays one sitting.
  List<({String label, AyahRange range})> _sittings(
    AppLocalizations l,
    KhatmPlan p,
    AyahRange day,
  ) {
    switch (p.split) {
      case SplitMode.single:
        return [(label: '', range: day)];
      case SplitMode.custom:
        if (p.customTimes.isEmpty) return [(label: '', range: day)];
        final parts = KhatmPlan.splitDay(day, p.customTimes.length, _counts);
        final times = [...p.customTimes]..sort();
        return [
          for (var i = 0; i < parts.length; i++)
            (label: _hm(times[i]), range: parts[i]),
        ];
      case SplitMode.prayers:
        final s = widget.services.settings.value;
        if (s.place == null || s.method == null) {
          return [(label: '', range: day)];
        }
        final now = DateTime.parse(_today);
        final sched = scheduleFor(
          place: s.place!,
          year: now.year,
          month: now.month,
          day: now.day,
          method: s.method!,
          asr: s.asr,
          isRamadan: isRamadanOn(now),
        );
        final entries = [
          for (final pr in const [
            Prayer.fajr,
            Prayer.dhuhr,
            Prayer.asr,
            Prayer.maghrib,
            Prayer.isha,
          ])
            sched.entries.where((e) => e.prayer == pr).firstOrNull,
        ].whereType<ScheduleEntry>().toList();
        if (entries.isEmpty) return [(label: '', range: day)];
        final parts = KhatmPlan.splitDay(day, entries.length, _counts);
        return [
          for (var i = 0; i < parts.length; i++)
            (
              label:
                  '${prayerLabel(contentL(context), entries[i].prayer)} · '
                  '${latinDigits(timeLabel(context, entries[i].local))}',
              range: parts[i],
            ),
        ];
    }
  }

  Widget _chips<T>(List<(T, String)> items, T value, void Function(T) on) =>
      Wrap(
        spacing: Space.s,
        runSpacing: Space.s,
        children: [
          for (final (v, label) in items)
            ChoiceChip(
              label: Text(label),
              selected: value == v,
              onSelected: (_) => on(v),
            ),
        ],
      );

  Widget _stepper(
    String text, {
    VoidCallback? onMinus,
    VoidCallback? onPlus,
    required TextStyle? style,
  }) => Row(
    children: [
      IconButton.outlined(
        tooltip: '-',
        onPressed: onMinus,
        icon: const Icon(Icons.remove),
      ),
      Expanded(
        child: Center(child: Text(text, style: style)),
      ),
      IconButton.outlined(
        tooltip: '+',
        onPressed: onPlus,
        icon: const Icon(Icons.add),
      ),
    ],
  );

  List<Widget> _setup(AppLocalizations l, AppColors c, TextTheme t) {
    final days = _setupDays;
    final perDay = (_totalAyat / days).round();
    final first = _byLength
        ? KhatmPlan.rangeForWeighted(0, days, _counts, _weights)
        : KhatmPlan.rangeFor(0, days, _counts);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.page),
        child: Text(l.khatmHint, style: t.bodyMedium!.copyWith(color: c.quiet)),
      ),
      const SizedBox(height: Space.l),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l),
        child: CreamCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _chips<bool>(
                [(false, l.khatmModeDays), (true, l.khatmModeTime)],
                _byTime,
                (v) => setState(() => _byTime = v),
              ),
              const SizedBox(height: Space.m),
              if (!_byTime) ...[
                _chips<int>(
                  [
                    for (final d in [7, 14, 30, 60, 90]) (d, l.khatmDays(d)),
                  ],
                  _choice,
                  (d) => setState(() => _choice = d),
                ),
                const SizedBox(height: Space.m),
                _stepper(
                  l.khatmDays(_choice),
                  style: t.titleLarge,
                  onMinus: _choice > 1 ? () => setState(() => _choice--) : null,
                  onPlus: _choice < 365
                      ? () => setState(() => _choice++)
                      : null,
                ),
              ] else ...[
                _stepper(
                  l.khatmMinutes(_minutes),
                  style: t.titleLarge,
                  onMinus: _minutes > 5
                      ? () => setState(() => _minutes -= 5)
                      : null,
                  onPlus: _minutes < 240
                      ? () => setState(() => _minutes += 5)
                      : null,
                ),
                const SizedBox(height: Space.s),
                Text(l.khatmPaceLabel, style: t.labelMedium),
                _stepper(
                  l.khatmPace(
                    latinDigits(
                      _pace == _pace.roundToDouble()
                          ? _pace.round().toString()
                          : _pace.toString(),
                    ),
                  ),
                  style: t.titleMedium,
                  onMinus: _pace > 0.5
                      ? () => setState(() => _pace -= 0.5)
                      : null,
                  onPlus: _pace < 30
                      ? () => setState(() => _pace += 0.5)
                      : null,
                ),
              ],
              const SizedBox(height: Space.m),
              Center(
                child: Text(
                  l.khatmResultDays(days, perDay),
                  style: t.titleMedium!.copyWith(color: c.accentText),
                ),
              ),
              const SizedBox(height: 2),
              Center(child: Text(_rangeText(l, first), style: t.labelMedium)),
              const SizedBox(height: Space.m),
              Text(l.khatmSplitTitle, style: t.labelLarge),
              const SizedBox(height: Space.s),
              _chips<SplitMode>(
                [
                  (SplitMode.single, l.khatmSplitOne),
                  (SplitMode.prayers, l.khatmSplitPrayers),
                  (SplitMode.custom, l.khatmSplitCustom),
                ],
                _split,
                (v) => setState(() => _split = v),
              ),
              if (_split == SplitMode.prayers &&
                  (widget.services.settings.value.place == null ||
                      widget.services.settings.value.method == null))
                Padding(
                  padding: const EdgeInsets.only(top: Space.s),
                  child: Text(
                    l.khatmNeedPrayerTimes,
                    style: t.labelMedium!.copyWith(color: c.quiet),
                  ),
                ),
              if (_split == SplitMode.custom) ...[
                const SizedBox(height: Space.s),
                Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final m in _custom)
                      InputChip(
                        label: Text(_hm(m)),
                        onDeleted: () => setState(() => _custom.remove(m)),
                      ),
                    if (_custom.length < 6)
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 18),
                        label: Text(l.khatmAddTime),
                        onPressed: _addTime,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: Space.s),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.khatmBalance, style: t.titleMedium),
                subtitle: Text(l.khatmBalanceHint, style: t.bodySmall),
                value: _byLength,
                onChanged: (v) => setState(() => _byLength = v),
              ),
              const SizedBox(height: Space.s),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final p = KhatmPlan(
                      start: _today,
                      days: days,
                      minutesPerDay: _byTime ? _minutes : null,
                      ayatPerMinute: _byTime ? _pace : null,
                      split: _split,
                      customTimes: _split == SplitMode.custom
                          ? [..._custom]
                          : const [],
                      byLength: _byLength,
                    );
                    await p.save();
                    if (mounted) setState(() => _plan = p);
                  },
                  child: Text(l.khatmStart),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _plan_(AppLocalizations l, AppColors c, TextTheme t) {
    final p = _plan!;
    final calendarDay = p.dayIndex(_today);
    // Behind schedule: stay on the first unread day (nothing is skipped).
    final today = p.focusDay(_today);
    final range = p.rangeOf(today, _counts, _weights);
    final isDone = p.done.contains(today);
    final sittings = _sittings(l, p, range);
    Future<void> toggle(int d) async {
      p.done.contains(d) ? p.done.remove(d) : p.done.add(d);
      await p.save();
      if (mounted) setState(() {});
    }

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l),
        child: CreamCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.finished ? l.khatmComplete : l.khatmToday(today + 1, p.days),
                style: t.labelLarge!.copyWith(color: c.accentText),
              ),
              const SizedBox(height: Space.xs),
              Text(_rangeText(l, range), style: t.titleLarge),
              if (today < calendarDay && !p.finished) ...[
                const SizedBox(height: Space.xs),
                Text(
                  l.khatmCatchUp(today + 1),
                  style: t.labelMedium!.copyWith(color: c.quiet),
                ),
              ],
              const SizedBox(height: Space.m),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: p.done.length / p.days),
                  duration: motion(context, const Duration(milliseconds: 600)),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 5,
                    color: c.primary,
                    backgroundColor: c.line,
                  ),
                ),
              ),
              if (sittings.length > 1) ...[
                const SizedBox(height: Space.m),
                Text(l.khatmSittings, style: t.labelLarge),
                const SizedBox(height: Space.xs),
                for (final s in sittings)
                  InkWell(
                    onTap: () => _open(s.range),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.label,
                            style: t.labelLarge!.copyWith(color: c.primary),
                          ),
                          Text(_rangeText(l, s.range), style: t.bodyMedium),
                        ],
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: Space.m),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _open(range),
                  child: Text(l.khatmOpen),
                ),
              ),
              const SizedBox(height: Space.s),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _openFull(range),
                  child: Text(l.khatmOpenFull),
                ),
              ),
              const SizedBox(height: Space.s),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => toggle(today),
                  icon: Icon(
                    isDone ? Icons.check : Icons.circle_outlined,
                    size: 18,
                  ),
                  label: Text(isDone ? l.khatmRead : l.khatmMarkRead),
                ),
              ),
            ],
          ),
        ),
      ),
      SectionTitle(l.khatmNext),
      for (var d = today + 1; d < p.days && d <= today + 6; d++)
        HairlineRow(
          title: l.khatmToday(d + 1, p.days),
          subtitle: _rangeText(l, p.rangeOf(d, _counts, _weights)),
          trailing: p.done.contains(d)
              ? Icon(Icons.check_circle, color: c.accent)
              : null,
          onTap: () => toggle(d),
        ),
      const SizedBox(height: Space.m),
      Center(
        child: TextButton.icon(
          icon: const Icon(Icons.restart_alt),
          label: Text(l.khatmRestart),
          onPressed: () async {
            await KhatmPlan.clear();
            if (mounted) setState(() => _plan = null);
          },
        ),
      ),
    ];
  }
}
