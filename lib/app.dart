import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import 'app_services.dart';
import 'core/design/paper.dart';
import 'core/design/season_scope.dart';
import 'features/calendar/season.dart';
import 'core/design/theme.dart';
import 'l10n/app_localizations.dart';
import 'ui/labels.dart' show ContentLanguage;
import 'ui/shell.dart';

/// Root widget. Language follows the user's setting, or the device when unset.
/// [locale] forces a language (tests, screenshots).
class MuslimApp extends StatefulWidget {
  const MuslimApp({
    super.key,
    required this.services,
    this.locale,
    this.initialTab = 0,
    this.themeMode,
    this.startup,
    this.seasonOverride,
  });

  final AppServices services;
  final Locale? locale;
  final int initialTab;

  /// Tests only; normally the user's Appearance setting decides.
  final ThemeMode? themeMode;

  /// Tests and screenshots only; normally the season comes from the Hijri date.
  final Season? seasonOverride;

  /// Runs once after the first frame (development scenes only).
  final Future<void> Function(BuildContext)? startup;

  @override
  State<MuslimApp> createState() => _MuslimAppState();
}

class _MuslimAppState extends State<MuslimApp> {
  Widget? _built;
  String? _sig;

  /// Reading progress changes on every verse and every opened surah. It must
  /// not rebuild the whole app (theme, all five tabs) while a page is sliding
  /// in, which is what made opening the Quran feel heavy. Everything else
  /// still rebuilds as before.
  String _signature() {
    final j = widget.services.settings.value.toJson()
      ..remove('lastReadSurah')
      ..remove('lastReadAyah')
      // Only the readers use the text size and they redraw themselves.
      ..remove('arabicFontScale')
      // Alert choices only matter to Settings and the alert planner.
      ..remove('alerts');
    return jsonEncode(j);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.services.settings,
      builder: (context, _) {
        final sig = _signature();
        final cached = _built;
        if (cached != null && sig == _sig) return cached;
        _sig = sig;
        return _built = _buildApp(context);
      },
    );
  }

  Widget _buildApp(BuildContext context) {
    final services = widget.services;
    final locale = widget.locale;
    final themeMode = widget.themeMode;
    final seasonOverride = widget.seasonOverride;
    final initialTab = widget.initialTab;
    final startup = widget.startup;
    final code = services.settings.value.localeCode;
    final lang =
        locale?.languageCode ??
        code ??
        PlatformDispatcher.instance.locale.languageCode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale ?? (code == null ? null : Locale(code)),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      builder: (context, child) => MediaQuery(
        // With page transitions off, every animation helper sees "reduced motion".
        data: MediaQuery.of(context).copyWith(
          disableAnimations:
              MediaQuery.of(context).disableAnimations ||
              !services.settings.value.transitions,
        ),
        child: ContentLanguage(
          code: services.settings.value.contentLocaleCode,
          child: SeasonScope(
            season: seasonOverride ?? seasonFor(services.now()),
            // On a phone every page already carries its own paper, so no second
            // full-screen layer is drawn. On wide windows (tablet, desktop,
            // web) a phone-width column sits in the middle and the paper
            // fills the sides.
            child: MediaQuery.sizeOf(context).width <= 640
                ? child!
                : PaperBackdrop(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: ClipRect(child: child!),
                      ),
                    ),
                  ),
          ),
        ),
      ),
      theme: buildTheme(
        brightness: Brightness.light,
        languageCode: lang,
        transitions: services.settings.value.transitions,
      ),
      darkTheme: buildTheme(
        brightness: Brightness.dark,
        languageCode: lang,
        transitions: services.settings.value.transitions,
      ),
      themeMode:
          themeMode ??
          switch (services.settings.value.themeMode) {
            'light' => ThemeMode.light,
            'dark' => ThemeMode.dark,
            _ => ThemeMode.system,
          },
      home: Shell(
        services: services,
        initialIndex: initialTab,
        onStart: startup,
      ),
    );
  }
}

/// Shown when a bundled dataset fails its integrity check.
class DataErrorApp extends StatelessWidget {
  const DataErrorApp({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          final l = AppLocalizations.of(context);
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(l.dataError, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                    if (onRetry != null)
                      TextButton(onPressed: onRetry, child: Text(l.retry)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The first frame: the app's own paper colour with the icon, shown while the
/// data loads. When the app is ready it fades in over it, so starting the app
/// is one soft change rather than white, then a jump.
class BootGate extends StatefulWidget {
  const BootGate({super.key, required this.boot});
  final Future<Widget> boot;
  @override
  State<BootGate> createState() => _BootGateState();
}

class _BootGateState extends State<BootGate> {
  Widget? _app;

  @override
  void initState() {
    super.initState();
    widget.boot.then((w) {
      if (mounted) setState(() => _app = w);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    final bg = dark ? const Color(0xFF14291F) : const Color(0xFFF4EBDA);
    final app = _app;
    if (app != null) return app;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: bg,
        child: Center(
          child: Image.asset(
            'assets/icons/app_icon.png',
            width: 112,
            height: 112,
          ),
        ),
      ),
    );
  }
}
