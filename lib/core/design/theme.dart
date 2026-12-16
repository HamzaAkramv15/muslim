import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'paper.dart';
import 'tokens.dart';
import 'typography.dart';

export 'dayline.dart';
export 'scenic.dart';
export 'tokens.dart';
export 'typography.dart';

/// Single place where the app's look is assembled from tokens.
ThemeData buildTheme({
  required Brightness brightness,
  required String languageCode,
  bool transitions = true,
}) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final type = AppType(languageCode);
  final text = type.textTheme(c);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    secondary: c.accent,
    onSecondary: c.ink,
    error: c.error,
    onError: c.surface,
    surface: c.background,
    onSurface: c.ink,
    surfaceContainerHighest: c.mist,
    outline: c.line,
    outlineVariant: c.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.background,
    textTheme: text,
    fontFamily: AppType.ui,
    fontFamilyFallback: type.fallback,
    splashFactory: InkRipple.splashFactory,
    pageTransitionsTheme: transitions
        ? const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: PaperPageTransitions(
                ZoomPageTransitionsBuilder(),
              ),
              TargetPlatform.iOS: PaperPageTransitions(
                CupertinoPageTransitionsBuilder(),
              ),
              TargetPlatform.macOS: PaperPageTransitions(
                CupertinoPageTransitionsBuilder(),
              ),
              TargetPlatform.linux: PaperPageTransitions(
                ZoomPageTransitionsBuilder(),
              ),
              TargetPlatform.windows: PaperPageTransitions(
                ZoomPageTransitionsBuilder(),
              ),
              TargetPlatform.fuchsia: PaperPageTransitions(
                ZoomPageTransitionsBuilder(),
              ),
            },
          )
        : const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _Instant(),
              TargetPlatform.iOS: _Instant(),
              TargetPlatform.macOS: _Instant(),
              TargetPlatform.linux: _Instant(),
              TargetPlatform.windows: _Instant(),
              TargetPlatform.fuchsia: _Instant(),
            },
          ),
    dividerColor: c.line,
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    appBarTheme: AppBarThemeData(
      backgroundColor: Colors.transparent,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: type.title(c),
      shape: Border(
        bottom: BorderSide(color: c.accent.withValues(alpha: 0.45)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: c.mist,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => type
            .caption(c)
            .copyWith(
              color: s.contains(WidgetState.selected) ? c.primary : c.quiet,
              fontWeight: s.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected) ? c.primary : c.quiet,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.panel)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.mist,
      hintStyle: type.body(c).copyWith(color: c.quiet),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.m,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.field),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.field),
        borderSide: BorderSide(color: c.primary, width: 1.5),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.quiet,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : c.mist,
      ),
      trackOutlineColor: WidgetStateProperty.all(c.line),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.primary,
      inactiveTrackColor: c.line,
      thumbColor: c.primary,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : null,
      ),
      checkColor: WidgetStateProperty.all(c.onPrimary),
      side: BorderSide(color: c.quiet, width: 1.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: Space.xl),
        textStyle: type.label(c),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primary,
        minimumSize: const Size(48, 48),
        textStyle: type.label(c),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.ink,
        minimumSize: const Size(48, 48),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      contentTextStyle: type.body(c).copyWith(color: c.background),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.field),
      ),
    ),
    extensions: [c],
  );
  return base;
}

/// No transition at all: the page is simply there. Used when the user turns
/// page transitions off in Settings.
class _Instant extends PageTransitionsBuilder {
  const _Instant();
  @override
  Duration get transitionDuration => Duration.zero;
  @override
  Duration get reverseTransitionDuration => Duration.zero;
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => PaperBackdrop(child: child);
}
