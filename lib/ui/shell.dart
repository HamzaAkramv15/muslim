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

  /// Last time a finger was on the screen. Background warm-up (building tabs,
  /// decoding pictures) only runs while the user is idle, never mid-scroll.
  DateTime _lastTouch = DateTime.now();

  Future<void> _untilIdle() async {
    // (The widget-test binding forbids pending timers.)
    if (WidgetsBinding.instance is! WidgetsFlutterBinding) return;
    while (mounted &&
        DateTime.now().difference(_lastTouch) <
            const Duration(milliseconds: 900)) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
  }

  @override
  void initState() {
    super.initState();
    // Decode the pictures every tab uses once the first frame is out, so a
    // tab opens with its header already in memory.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Not during the opening fade: decoding four big pictures right then
      // would make it stutter.
      if (WidgetsBinding.instance is WidgetsFlutterBinding) {
        await Future<void>.delayed(const Duration(milliseconds: 900));
      }
      if (!mounted) return;
      final dark = Theme.of(context).brightness == Brightness.dark;
      for (final path in [
        // The paper behind every pushed page, then the Settings header.
        dark
            ? 'assets/images/frames/bg_app_dark.webp'
            : 'assets/images/frames/bg_app_light.webp',
        'assets/images/scenes/village_street.webp',
        'assets/images/scenes/watercolor_courtyard.webp',
        'assets/images/scenes/desert_ruins_oasis.webp',
        'assets/images/scenes/library_interior.webp',
        'assets/images/scenes/courtyard_arch_mosque.webp',
        'assets/images/scenes/desert_city_dusk.webp',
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
      await _untilIdle();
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
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _lastTouch = DateTime.now(),
          onPointerMove: (_) => _lastTouch = DateTime.now(),
          onPointerUp: (_) => _lastTouch = DateTime.now(),
          child: IndexedStack(
            index: _index,
            children: [
              for (var i = 0; i < pages.length; i++)
                _built.contains(i) ? pages[i] : const SizedBox.shrink(),
            ],
          ),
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
