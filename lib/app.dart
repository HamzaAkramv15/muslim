import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import 'app_services.dart';
import 'core/design/paper.dart';
import 'core/design/season_scope.dart';
import 'features/calendar/season.dart';
import 'core/design/theme.dart';
import 'l10n/app_localizations.dart';
import 'ui/shell.dart';

/// Root widget. Language follows the user's setting, or the device when unset.
/// [locale] forces a language (tests, screenshots).
class MuslimApp extends StatelessWidget {
  const MuslimApp({
    super.key,
    required this.services,
    this.locale,
    this.initialTab = 0,
    this.themeMode = ThemeMode.system,
    this.startup,
    this.seasonOverride,
  });

  final AppServices services;
  final Locale? locale;
  final int initialTab;
  final ThemeMode themeMode;

  /// Tests and screenshots only; normally the season comes from the Hijri date.
  final Season? seasonOverride;

  /// Runs once after the first frame (development scenes only).
  final Future<void> Function(BuildContext)? startup;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: services.settings,
      builder: (context, _) {
        final code = services.settings.value.localeCode;
        final lang = locale?.languageCode ??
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
          builder: (context, child) => SeasonScope(
          season: seasonOverride ?? seasonFor(services.now()),
          child: PaperBackdrop(
            // On wide windows (tablet, desktop, web) keep a phone-width
            // reading column in the middle; the paper fills the sides.
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ClipRect(child: child!),
              ),
            ),
          )),
          theme: buildTheme(brightness: Brightness.light, languageCode: lang),
          darkTheme:
              buildTheme(brightness: Brightness.dark, languageCode: lang),
          themeMode: themeMode,
          home: Shell(
              services: services, initialIndex: initialTab, onStart: startup),
        );
      },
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
                    Text(message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12)),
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
