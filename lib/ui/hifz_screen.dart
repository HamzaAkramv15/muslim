import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/hifz/hifz_plan.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'reader_screen.dart';

/// Memorisation plan: one surah cut into daily portions, each learned portion
/// returning for revision. It divides ayat and keeps dates; nothing else.
class HifzScreen extends StatefulWidget {
  const HifzScreen({super.key, required this.services, this.today});
  final AppServices services;

  /// Injected in tests; the device date otherwise.
  final DateTime? today;

  @override
  State<HifzScreen> createState() => _HifzScreenState();
}

class _HifzScreenState extends State<HifzScreen> {
  HifzPlan? _plan;
  bool _loaded = false;
  int _surah = 67;
  int _from = 1;
  int? _to;
  int _perDay = 3;

  DateTime get _today {
    final n = widget.today ?? DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  int get _ayat => widget.services.surahs[_surah - 1].ayat;
  int get _toAyah => (_to ?? _ayat).clamp(_from, _ayat);

  @override
  void initState() {
    super.initState();
    HifzPlan.load().then((p) {
      if (mounted) {
        setState(() {
          _plan = p;
          _loaded = true;
        });
      }
    });
  }

  String _range(int s, int a, int b) {
    final surah = widget.services.surahs[s - 1];
    return a == b
        ? verseRef(context, surah, a)
        : '${verseRef(context, surah, a)}–$b';
  }

  Future<void> _start() async {
    final p = HifzPlan(
      surah: _surah,
      fromAyah: _from,
      toAyah: _toAyah,
      ayatPerDay: _perDay,
      start: HifzPlan.dayKey(_today),
    );
    await p.save();
    setState(() => _plan = p);
  }

  Future<void> _changed() async {
    await _plan!.save();
    setState(() {});
  }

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
                  title: l.hifzTitle,
                  back: true,
                  image: 'assets/images/scenes/library_interior.webp',
                ),
                if (_plan == null) ..._setup(l, c, t) else ..._view(l, c, t),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.xl,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    l.hifzNote,
                    textAlign: TextAlign.center,
                    style: t.labelMedium,
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _setup(AppLocalizations l, AppColors c, TextTheme t) {
    final surahs = widget.services.surahs;
    return [
      SectionTitle(l.hifzChooseSurah),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.page),
        child: DropdownButton<int>(
          isExpanded: true,
          value: _surah,
          items: [
            for (final s in surahs)
              DropdownMenuItem(
                value: s.number,
                child: Text('${s.number}. ${surahLabel(context, s)}'),
              ),
          ],
          onChanged: (v) => setState(() {
            _surah = v!;
            _from = 1;
            _to = null;
          }),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.page),
        child: Text(l.hifzFromTo(_from, _toAyah), style: t.bodyMedium),
      ),
      RangeSlider(
        min: 1,
        max: _ayat.toDouble(),
        divisions: _ayat > 1 ? _ayat - 1 : null,
        values: RangeValues(_from.toDouble(), _toAyah.toDouble()),
        onChanged: _ayat > 1
            ? (v) => setState(() {
                _from = v.start.round();
                _to = v.end.round();
              })
            : null,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.page),
        child: Text(l.hifzPerDay(_perDay), style: t.bodyMedium),
      ),
      Slider(
        min: 1,
        max: 20,
        divisions: 19,
        value: _perDay.toDouble(),
        onChanged: (v) => setState(() => _perDay = v.round()),
      ),
      Padding(
        padding: const EdgeInsets.all(Space.page),
        child: FilledButton(onPressed: _start, child: Text(l.hifzStart)),
      ),
    ];
  }

  List<Widget> _view(AppLocalizations l, AppColors c, TextTheme t) {
    final p = _plan!;
    final next = p.nextPortion;
    final due = p.due(_today);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.page,
          Space.m,
          Space.page,
          Space.s,
        ),
        child: Text(
          l.hifzProgress(p.learned.length, p.portions),
          style: t.titleMedium,
        ),
      ),
      SectionTitle(l.hifzNext),
      if (next == null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: Text(l.hifzAllDone, style: t.bodyMedium),
        )
      else
        Builder(
          builder: (context) {
            final (a, b) = p.portion(next);
            return Column(
              children: [
                HairlineRow(
                  leading: Icon(Icons.menu_book_outlined, color: c.primary),
                  title: _range(p.surah, a, b),
                  subtitle: l.hifzOpen,
                  trailing: Icon(Icons.chevron_right, color: c.quiet),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReaderScreen(
                        services: widget.services,
                        surah: p.surah,
                        initialAyah: a,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.page),
                  child: FilledButton(
                    onPressed: () {
                      p.markLearned(next, _today);
                      _changed();
                    },
                    child: Text(l.hifzMarkLearned),
                  ),
                ),
              ],
            );
          },
        ),
      SectionTitle(l.hifzRevisionTitle),
      if (due.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: Text(l.hifzRevisionNone, style: t.bodyMedium),
        )
      else
        for (final d in due)
          Builder(
            builder: (context) {
              final (a, b) = p.portion(d.portion);
              return CheckboxListTile(
                value: false,
                onChanged: (_) {
                  p.markReviewed(d.portion, d.gap);
                  _changed();
                },
                title: Text(
                  l.hifzRevisionRow(_range(p.surah, a, b), d.gap),
                  style: t.bodyMedium,
                ),
              );
            },
          ),
      Padding(
        padding: const EdgeInsets.all(Space.page),
        child: TextButton(
          onPressed: () async {
            await HifzPlan.clear();
            setState(() => _plan = null);
          },
          child: Text(l.hifzDelete),
        ),
      ),
    ];
  }
}
