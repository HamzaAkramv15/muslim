import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeExtension;

/// Colour tokens. Nothing else in the app may use a raw hex colour.
/// Light: warm ivory paper, deep forest green, soft sage, a little brass.
/// Dark: deep green-charcoal surfaces with lighter sage text (not an inversion).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.sage,
    required this.mist,
    required this.ink,
    required this.quiet,
    required this.accent,
    required this.accentText,
    required this.line,
    required this.panel,
    required this.onPanel,
    required this.onPanelQuiet,
    required this.panelPattern,
    required this.error,
    required this.paperLow,
    required this.shadow,
    required this.grain,
  });

  final Color background, surface, primary, onPrimary;
  final Color sage, mist, ink, quiet, accent, accentText, line;
  final Color panel, onPanel, onPanelQuiet, panelPattern, error;

  /// Paper drifts from [background] at the top to [paperLow] at the bottom;
  /// [shadow] tints raised surfaces; [grain] is the fibre speckle colour.
  final Color paperLow, shadow, grain;

  static const light = AppColors(
    background: Color(0xFFF4EBDA),
    surface: Color(0xFFFBF6EA),
    primary: Color(0xFF1F3B2F),
    onPrimary: Color(0xFFF4EBDA),
    sage: Color(0xFF8A9A7E),
    mist: Color(0xFFEBE0CB),
    ink: Color(0xFF1F2A24),
    quiet: Color(
      0xFF5A5647,
    ), // darker than the first suggestion for AA contrast
    accent: Color(0xFFB08D4F),
    accentText: Color(0xFF76591F), // brass dark enough to read as text
    line: Color(0xFFDDD0B6),
    panel: Color(0xFF1F3B2F),
    onPanel: Color(0xFFF4EBDA),
    onPanelQuiet: Color(0xFFCBD3BE),
    panelPattern: Color(0xFF8A9A7E),
    error: Color(0xFF9B3B32),
    paperLow: Color(0xFFEADCC2),
    shadow: Color(0xFF3A2E14),
    grain: Color(0xFF5A4A2A),
  );

  static const dark = AppColors(
    background: Color(0xFF14291F),
    surface: Color(0xFF1C3629),
    primary: Color(0xFFC9D8BF),
    onPrimary: Color(0xFF14291F),
    sage: Color(0xFF7F9A86),
    mist: Color(0xFF1F3A2C),
    ink: Color(0xFFF0E8D4),
    quiet: Color(0xFFB3B9A5),
    accent: Color(0xFFC9A961),
    accentText: Color(0xFFC9A961),
    line: Color(0xFF2D4A3A),
    panel: Color(0xFF234433),
    onPanel: Color(0xFFF0E8D4),
    onPanelQuiet: Color(0xFFBBC8B6),
    panelPattern: Color(0xFF7F9A86),
    error: Color(0xFFE08A80),
    paperLow: Color(0xFF0F2018),
    shadow: Color(0xFF000000),
    grain: Color(0xFFE0D4B0),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) =>
      t < 0.5 ? this : (other as AppColors? ?? this);
}

extension AppColorsContext on BuildContext {
  /// Needs the theme extension installed by [buildTheme].
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = math.max(la, lb), lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// 4-point spacing scale.
class Space {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const huge = 48.0;
  static const page = 24.0; // side margin of every page
}

/// Radius scale: different jobs get different shapes.
class Radii {
  static const field = 12.0;
  static const card = 20.0;
  static const panel = 28.0;
  static const pill = 999.0;
}

/// Motion: short and purposeful, skipped when reduced motion is on.
class Motion {
  static const quick = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 240);
  static const curve = Curves.easeOutCubic;
}

/// Shadow logic. Light surfaces get a soft two-layer shadow tinted with the
/// forest ink; dark surfaces use a lighter border instead of shadow.
class AppShadows {
  static List<BoxShadow> raised(AppColors c, {bool dark = false}) => dark
      ? const []
      : [
          BoxShadow(
            color: c.shadow.withValues(alpha: 0.06),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: c.shadow.withValues(alpha: 0.10),
            blurRadius: 28,
            spreadRadius: -6,
            offset: const Offset(0, 14),
          ),
        ];
}
