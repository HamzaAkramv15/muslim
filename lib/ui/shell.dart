import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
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
  const Shell({
    super.key,
    required this.services,
    this.initialIndex = 0,
    this.onStart,
  });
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
        await precacheImage(
          ResizeImage(AssetImage(path), width: 1080),
          context,
        );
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
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < pages.length; i++)
              if (_built.contains(i))
                _TabFade(active: i == _index, child: pages[i]),
          ],
        ),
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

  NavigationDestination _dest(NavGlyph g, String label) =>
      NavigationDestination(
        icon: Builder(builder: (c) => NavIcon(g, color: c.colors.quiet)),
        selectedIcon: Builder(
          builder: (c) => NavIcon(g, color: c.colors.primary),
        ),
        label: label,
      );
}

/// Shows a tab with a soft cross-fade. Inactive tabs keep their state but are
/// not painted, not hit-tested and have their animations paused.
class _TabFade extends StatefulWidget {
  const _TabFade({required this.active, required this.child});
  final bool active;
  final Widget child;
  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 200),
    value: widget.active ? 1 : 0,
  );

  @override
  void didUpdateWidget(_TabFade old) {
    super.didUpdateWidget(old);
    if (widget.active != old.active) {
      widget.active ? _c.forward() : _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final hidden = _c.isDismissed;
        final t = Curves.easeOutCubic.transform(_c.value);
        return Offstage(
          offstage: hidden,
          child: TickerMode(
            enabled: !hidden,
            child: IgnorePointer(
              ignoring: !widget.active,
              child: Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 10),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
