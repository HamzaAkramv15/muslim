import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/paper.dart' show PaperVeil;
import '../core/design/theme.dart';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'learn_screen.dart';
import 'library_screen.dart';
import 'prayer_screen.dart';
import 'quran_screen.dart';

/// Five destinations: Home, Quran, Learn, Prayer, Library. Search and
/// settings are reachable from the headers, not from the bar.
class Shell extends StatefulWidget {
  const Shell(
      {super.key, required this.services, this.initialIndex = 0, this.onStart});
  final AppServices services;
  final int initialIndex;
  final Future<void> Function(BuildContext)? onStart;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int _index = widget.initialIndex;

  /// Tabs are built the first time they are opened and kept afterwards, so
  /// starting the app no longer builds all five pages at once.
  late final Set<int> _built = {widget.initialIndex};

  @override
  void initState() {
    super.initState();
    // Decode the pictures every tab uses once the first frame is out, so a
    // tab opens with its header already in memory.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Not during the opening fade: decoding four big pictures right then
      // would make it stutter.
      if (WidgetsBinding.instance is WidgetsFlutterBinding) {
        await Future<void>.delayed(const Duration(milliseconds: 1800));
      }
      if (!mounted) return;
      for (final path in const [
        'assets/images/scenes/watercolor_courtyard.webp',
        'assets/images/scenes/desert_ruins_oasis.webp',
        'assets/images/scenes/library_interior.webp',
        'assets/images/scenes/courtyard_arch_mosque.webp',
      ]) {
        if (!mounted) return;
        await precacheImage(ResizeImage(AssetImage(path), width: 1080), context);
      }
    });
    // Quietly build the other tabs one by one while the first is on screen, so
    // opening one later is a gentle fade of something already ready instead of
    // a sudden build.
    // (Skipped under the widget-test binding, which forbids pending timers.)
    if (WidgetsBinding.instance is WidgetsFlutterBinding) _warm();
    if (widget.onStart != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onStart!(context);
      });
    }
  }

  Future<void> _warm() async {
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    for (var i = 0; i < 5; i++) {
      if (!mounted) return;
      if (!_built.contains(i)) setState(() => _built.add(i));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  void _open(int i) => setState(() {
        _index = i;
        _built.add(i);
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.services;
    final pages = [
      HomeScreen(services: s, onOpenTab: _open),
      QuranScreen(services: s),
      LearnScreen(services: s, onOpenTab: _open),
      PrayerScreen(services: s),
      LibraryScreen(services: s),
    ];
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Stack(fit: StackFit.expand, children: [
          for (var i = 0; i < pages.length; i++)
            if (_built.contains(i)) _Tab(active: i == _index, child: pages[i]),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _open,
        destinations: [
          _dest(NavGlyph.home, l.navHome),
          _dest(NavGlyph.quran, l.navQuran),
          _dest(NavGlyph.learn, l.navLearn),
          _dest(NavGlyph.prayer, l.navPrayer),
          _dest(NavGlyph.library, l.navLibrary),
        ],
      ),
    );
  }

  NavigationDestination _dest(NavGlyph g, String label) => NavigationDestination(
        icon: Builder(
            builder: (c) => NavIcon(g, color: c.colors.quiet)),
        selectedIcon: Builder(
            builder: (c) => NavIcon(g, color: c.colors.primary)),
        label: label,
      );
}

/// One tab. Hidden tabs keep their state but are not painted, not touched and
/// have their animations paused. A tab that is opened melts in through a veil
/// of paper colour (see [PaperVeil]); nothing is made see-through, so it costs
/// one rectangle per frame.
class _Tab extends StatefulWidget {
  const _Tab({required this.active, required this.child});
  final bool active;
  final Widget child;
  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 300), value: 1);
  late final Animation<double> _cover =
      ReverseAnimation(CurvedAnimation(parent: _c, curve: Curves.easeOut));

  @override
  void didUpdateWidget(_Tab old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _c.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // _c runs 0 -> 1 on opening, so the cover (1 - value) goes 1 -> 0, and a
    // tab at rest (value 1) has no cover.
    return Offstage(
      offstage: !widget.active,
      child: TickerMode(
        enabled: widget.active,
        child: PaperVeil(cover: _cover, child: widget.child),
      ),
    );
  }
}
