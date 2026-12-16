import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/khatm/khatm_plan.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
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

  late final List<int> _counts = [
    for (final s in widget.services.surahs) s.ayat,
  ];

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

  List<Widget> _setup(AppLocalizations l, AppColors c, TextTheme t) => [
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
            Wrap(
              spacing: Space.s,
              runSpacing: Space.s,
              children: [
                for (final d in [7, 14, 30, 60, 90])
                  ChoiceChip(
                    label: Text(l.khatmDays(d)),
                    selected: _choice == d,
                    onSelected: (_) => setState(() => _choice = d),
                  ),
              ],
            ),
            const SizedBox(height: Space.m),
            Row(
              children: [
                IconButton.outlined(
                  tooltip: '-',
                  onPressed: _choice > 1
                      ? () => setState(() => _choice--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Center(
                    child: Text(l.khatmDays(_choice), style: t.titleLarge),
                  ),
                ),
                IconButton.outlined(
                  tooltip: '+',
                  onPressed: _choice < 365
                      ? () => setState(() => _choice++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: Space.m),
            Center(
              child: Text(
                _rangeText(l, KhatmPlan.rangeFor(0, _choice, _counts)),
                style: t.labelMedium,
              ),
            ),
            const SizedBox(height: Space.m),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final p = KhatmPlan(start: _today, days: _choice);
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

  List<Widget> _plan_(AppLocalizations l, AppColors c, TextTheme t) {
    final p = _plan!;
    final today = p.dayIndex(_today);
    final range = KhatmPlan.rangeFor(today, p.days, _counts);
    final isDone = p.done.contains(today);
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
              const SizedBox(height: Space.m),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _open(range),
                      child: Text(l.khatmOpen),
                    ),
                  ),
                  const SizedBox(width: Space.s),
                  Expanded(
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
            ],
          ),
        ),
      ),
      SectionTitle(l.khatmNext),
      for (var d = today + 1; d < p.days && d <= today + 6; d++)
        HairlineRow(
          title: l.khatmToday(d + 1, p.days),
          subtitle: _rangeText(l, KhatmPlan.rangeFor(d, p.days, _counts)),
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
