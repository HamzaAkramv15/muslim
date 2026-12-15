import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Typography system. Four voices, each with one job:
/// - PlexSerif: Latin headings and reading text.
/// - PlexSansArabic: the interface in both scripts (it carries matching Latin).
/// - Amiri: Arabic titles and headings.
/// - AmiriQuran: Quranic text only.
class AppType {
  const AppType(this.languageCode);
  final String languageCode;
  bool get arabic => languageCode == 'ar';

  static const serif = 'PlexSerif';
  static const ui = 'PlexSansArabic';
  static const arabicDisplay = 'Amiri';
  static const quran = 'AmiriQuran';

  String get display => arabic ? arabicDisplay : serif;
  List<String> get fallback => const [ui, arabicDisplay];

  TextStyle _s(String family, double size, FontWeight w, double h, Color c,
          {double spacing = 0}) =>
      TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          fontWeight: w,
          height: h,
          color: c,
          letterSpacing: spacing);

  // Arabic needs more line height and slightly larger sizes to feel equal.
  double _k(double size) => arabic ? size * 1.08 : size;
  double _h(double latin) => arabic ? latin + 0.3 : latin;

  TextStyle displayL(AppColors c) =>
      _s(display, _k(34), arabic ? FontWeight.w400 : FontWeight.w500, _h(1.15), c.ink,
          spacing: arabic ? 0 : -0.3);
  TextStyle headline(AppColors c) =>
      _s(display, _k(26), arabic ? FontWeight.w400 : FontWeight.w500, _h(1.2), c.ink);
  TextStyle title(AppColors c) =>
      _s(display, _k(20), arabic ? FontWeight.w400 : FontWeight.w500, _h(1.25), c.ink);
  TextStyle label(AppColors c) =>
      _s(ui, 15, FontWeight.w500, arabic ? 1.6 : 1.3, c.ink);
  TextStyle body(AppColors c) =>
      _s(ui, 16, FontWeight.w400, arabic ? 1.75 : 1.5, c.ink);
  TextStyle bodySmall(AppColors c) =>
      _s(ui, 14, FontWeight.w400, arabic ? 1.7 : 1.45, c.quiet);

  /// Long-form reading text (translations): serif for Latin scripts.
  TextStyle reading(AppColors c, {String? lang}) {
    final latin = lang == null || !const {'ar', 'ur', 'fa', 'bn', 'ru'}.contains(lang);
    return latin
        ? _s(serif, 17, FontWeight.w400, 1.6, c.ink)
        : _s(ui, 16, FontWeight.w400, 1.8, c.ink);
  }

  TextStyle caption(AppColors c) =>
      _s(ui, 12.5, FontWeight.w400, arabic ? 1.6 : 1.35, c.quiet);

  TextStyle numeralLarge(AppColors c, Color color) => TextStyle(
      fontFamily: serif,
      fontSize: 40,
      fontWeight: FontWeight.w500,
      height: 1.05,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()]);

  /// Quran text. Size and line height are user-adjustable; the font is not.
  TextStyle quranText(AppColors c, double scale) => TextStyle(
      fontFamily: quran, fontSize: 30 * scale, height: 2.15, color: c.ink);

  /// Large editorial title: short measure, tight tracking.
  TextStyle editorialTitle(AppColors c, {Color? color, double size = 40}) =>
      _s(display, _k(size), arabic ? FontWeight.w400 : FontWeight.w500,
          arabic ? 1.45 : 1.04, color ?? c.ink,
          spacing: arabic ? 0 : -0.8);

  /// One line under a title.
  TextStyle editorialDeck(AppColors c, {Color? color}) => TextStyle(
      fontFamily: arabic ? arabicDisplay : serif,
      fontFamilyFallback: fallback,
      fontStyle: arabic ? FontStyle.normal : FontStyle.italic,
      fontSize: _k(18),
      height: arabic ? 1.7 : 1.4,
      color: color ?? c.quiet);

  /// References, translator names, grading: small, steady, never decorative.
  TextStyle margin(AppColors c, {Color? color}) => _s(
      ui, 12.5, FontWeight.w500, arabic ? 1.6 : 1.3, color ?? c.quiet,
      spacing: arabic ? 0 : 0.2);

  /// Arabic that is not Quran: duas, hadith, headings inside stories.
  TextStyle arabicReading(AppColors c, {double size = 24, Color? color}) =>
      TextStyle(
          fontFamily: arabicDisplay,
          fontSize: size,
          height: 2.0,
          color: color ?? c.ink);

  /// Long English reading text.
  TextStyle readingLong(AppColors c) =>
      _s(serif, 17.5, FontWeight.w400, 1.65, c.ink);

  /// Dates, ranges, positions: tabular figures.
  TextStyle metadata(AppColors c, {Color? color}) => TextStyle(
      fontFamily: ui,
      fontSize: 12.5,
      color: color ?? c.quiet,
      fontFeatures: const [FontFeature.tabularFigures()]);

  TextTheme textTheme(AppColors c) => TextTheme(
        displayLarge: displayL(c),
        displayMedium: headline(c),
        headlineLarge: headline(c),
        headlineMedium: headline(c),
        headlineSmall: title(c),
        titleLarge: title(c),
        titleMedium: label(c),
        titleSmall: label(c).copyWith(fontSize: 14),
        bodyLarge: body(c),
        bodyMedium: body(c).copyWith(fontSize: 15),
        bodySmall: bodySmall(c),
        labelLarge: label(c),
        labelMedium: caption(c),
        labelSmall: caption(c),
      );
}
