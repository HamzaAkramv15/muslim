import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../l10n/app_localizations.dart';
import 'adhkar_screen.dart';
import 'fasting_days_screen.dart';
import 'jumuah_screen.dart';
import 'names_screen.dart';
import 'prophets_screen.dart';
import 'sahaba_screen.dart';
import 'wudu_steps_screen.dart';
import 'zakat_screen.dart';

/// One step of the path: an existing part of the app. Nothing here is new
/// content; the order is the app's suggestion and the screen says so.
class PathStep {
  const PathStep(this.id, this.icon);
  final String id;
  final IconData icon;
}

const pathSteps = [
  PathStep('wudu', Icons.water_drop_outlined),
  PathStep('prayer', Icons.schedule),
  PathStep('quran', Icons.menu_book_outlined),
  PathStep('adhkar', Icons.spa_outlined),
  PathStep('names', Icons.auto_awesome_outlined),
  PathStep('prophets', Icons.history_edu_outlined),
  PathStep('companions', Icons.groups_outlined),
  PathStep('jumuah', Icons.mosque_outlined),
  PathStep('fasting', Icons.nightlight_outlined),
  PathStep('zakat', Icons.calculate_outlined),
];

/// Which steps the person has marked done, kept only on this device.
class PathProgress {
  PathProgress(this.done);
  final Set<String> done;
  static const _key = 'path.done';

  static Future<PathProgress> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return PathProgress((p.getStringList(_key) ?? []).toSet());
  }

  Future<void> toggle(String id, [SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    if (!done.remove(id)) done.add(id);
    await p.setStringList(_key, done.toList());
  }
}

class PathScreen extends StatefulWidget {
  const PathScreen({
    super.key,
    required this.services,
    required this.onOpenTab,
  });
  final AppServices services;
  final void Function(int) onOpenTab;

  @override
  State<PathScreen> createState() => _PathScreenState();
}

class _PathScreenState extends State<PathScreen> {
  PathProgress? _progress;

  @override
  void initState() {
    super.initState();
    PathProgress.load().then((p) {
      if (mounted) setState(() => _progress = p);
    });
  }

  (String, String) _text(AppLocalizations l, String id) => switch (id) {
    'wudu' => (l.wuduStepsTitle, l.wuduStepsHint),
    'prayer' => (l.navPrayer, ''),
    'quran' => (l.navQuran, ''),
    'adhkar' => (l.adhkarTitle, l.adhkarRowHint),
    'names' => (l.namesTitle, ''),
    'prophets' => (l.prophetsTitle, ''),
    'companions' => (l.sahabaTitle, ''),
    'jumuah' => (l.jumuahTitle, l.jumuahCardHint),
    'fasting' => (l.fastingDaysTitle, l.fastingDaysRowHint),
    _ => (l.zakatTitle, ''),
  };

  void _open(String id) {
    final nav = Navigator.of(context);
    final today = DateTime.now();
    void push(Widget w) => nav.push(MaterialPageRoute(builder: (_) => w));
    switch (id) {
      case 'wudu':
        push(const WuduStepsScreen());
      case 'prayer':
        nav.pop();
        widget.onOpenTab(3);
      case 'quran':
        nav.pop();
        widget.onOpenTab(1);
      case 'adhkar':
        push(AdhkarScreen(services: widget.services, today: today));
      case 'names':
        push(const NamesScreen());
      case 'prophets':
        push(const ProphetsScreen());
      case 'companions':
        push(const SahabaScreen());
      case 'jumuah':
        push(JumuahScreen(services: widget.services, today: today));
      case 'fasting':
        push(FastingDaysScreen(services: widget.services, today: today));
      default:
        push(const ZakatScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final done = _progress?.done ?? <String>{};
    final n = pathSteps.where((s) => done.contains(s.id)).length;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.pathTitle,
            back: true,
            image: dark
                ? 'assets/images/scenes/night_arch_crescent.webp'
                : 'assets/images/scenes/desert_ruins_oasis.webp',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.m,
              Space.page,
              Space.s,
            ),
            child: Text(l.pathIntro, style: t.bodyMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.xs,
              Space.page,
              Space.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.pathProgress(n, pathSteps.length),
                  key: const Key('path-progress-text'),
                  style: t.labelMedium!.copyWith(color: c.accentText),
                ),
                const SizedBox(height: Space.xs),
                LinearProgressIndicator(
                  value: n / pathSteps.length,
                  minHeight: 6,
                  color: c.primary,
                  backgroundColor: c.line,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          ),
          for (var i = 0; i < pathSteps.length; i++)
            _row(l, c, t, i, done.contains(pathSteps[i].id)),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.l,
              Space.page,
              0,
            ),
            child: Text(
              l.pathNote,
              textAlign: TextAlign.center,
              style: t.labelMedium!.copyWith(color: c.quiet),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    AppLocalizations l,
    AppColors c,
    TextTheme t,
    int i,
    bool isDone,
  ) {
    final step = pathSteps[i];
    final (title, hint) = _text(l, step.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 3),
      child: CreamCard(
        key: Key('path-${step.id}'),
        onTap: () => _open(step.id),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.m,
          vertical: Space.m,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isDone ? c.primary : c.line,
              child: isDone
                  ? Icon(Icons.check, size: 20, color: c.onPrimary)
                  : Text('${i + 1}', style: t.labelLarge),
            ),
            const SizedBox(width: Space.m),
            Icon(step.icon, color: c.primary),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMedium),
                  if (hint.isNotEmpty) Text(hint, style: t.bodySmall),
                ],
              ),
            ),
            IconButton(
              key: Key('path-mark-${step.id}'),
              tooltip: isDone ? l.pathUnmark : l.pathMarkDone,
              icon: Icon(
                isDone ? Icons.check_circle : Icons.circle_outlined,
                color: isDone ? c.primary : c.quiet,
              ),
              onPressed: () async {
                final p = _progress ?? await PathProgress.load();
                await p.toggle(step.id);
                if (mounted) setState(() => _progress = p);
              },
            ),
          ],
        ),
      ),
    );
  }
}
