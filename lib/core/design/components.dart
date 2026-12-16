import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// A quiet, centred star pattern drawn from two overlapping squares, the base
/// of many Islamic geometric designs. Used sparingly: one panel, never as
/// wallpaper.
class StarPatternPainter extends CustomPainter {
  StarPatternPainter(this.color, {this.cell = 44});
  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height + cell; y += cell) {
      for (var x = 0.0; x < size.width + cell; x += cell) {
        _star(canvas, Offset(x, y), cell * 0.42, p);
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint p) {
    for (final turn in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = turn + i * math.pi / 2 + math.pi / 4;
        final pt = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      }
      path.close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(StarPatternPainter o) =>
      o.color != color || o.cell != cell;
}

/// The pattern faded out from one corner so it reads as a detail, not texture.
class StarField extends StatelessWidget {
  const StarField({
    super.key,
    required this.color,
    this.alignment = Alignment.topRight,
    this.cell = 44,
    this.radius = 0.62,
  });
  final Color color;
  final double cell;
  final double radius;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => RadialGradient(
            center: alignment as Alignment,
            radius: radius,
            colors: const [Color(0xB3FFFFFF), Color(0x00FFFFFF)],
          ).createShader(r),
          child: CustomPaint(
            painter: StarPatternPainter(color, cell: cell),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

/// A numbered eight-point star: the surah number badge.
class StarBadge extends StatelessWidget {
  const StarBadge(this.label, {super.key, this.size = 48});
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StarOutline(c.sage),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppType.ui,
              fontSize: size * 0.29,
              fontWeight: FontWeight.w500,
              color: c.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StarOutline extends CustomPainter {
  _StarOutline(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final c = s.center(Offset.zero);
    final r = s.width * 0.5 - 1;
    for (final turn in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = turn + i * math.pi / 2 + math.pi / 4;
        final pt = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      }
      path.close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_StarOutline o) => o.color != color;
}

/// Page title shared by the tab screens: a compact illustrated scene with the
/// title set over it and the actions at the top corner.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.image = 'assets/images/scenes/watercolor_courtyard.webp',
    this.back = false,
  });
  final String title;
  final List<Widget> actions;
  final String image;

  /// Show a back button (for pushed pages).
  final bool back;

  static const cream = Color(0xFFF7F0DF);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: cream,
            minimumSize: const Size(48, 48),
          ),
        ),
      ),
      child: SceneHeader(
        image: image,
        height: 168 + top,
        scrim: 0.40,
        fadeStart: 0.82,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            back ? Space.xs : Space.page,
            top + Space.xs,
            Space.s,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (back) const BackButton(),
                  const Spacer(),
                  ...actions,
                ],
              ),
              const Spacer(),
              Padding(
                padding: EdgeInsetsDirectional.only(start: back ? Space.l : 0),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: theme.textTheme.displayLarge!.copyWith(color: cream),
                  ),
                ),
              ),
              const SizedBox(height: Space.l),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.page,
        Space.xl,
        Space.page,
        Space.s,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A list row with a hairline below: for lists that should read like a
/// table of contents, not a stack of cards.
class HairlineRow extends StatelessWidget {
  const HairlineRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.last = false,
  });
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.page,
        vertical: Space.m + 2,
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: Space.l)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.titleMedium!.copyWith(
                    fontSize: 16.5,
                    color: enabled ? c.ink : c.quiet,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: t.bodySmall),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: Space.m), trailing!],
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      enabled: enabled,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 3),
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(onTap: enabled ? onTap : null, child: row),
          ),
        ),
      ),
    );
  }
}

/// Soft surface for grouped content that deserves a container.
class QuietCard extends StatelessWidget {
  const QuietCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.page),
      child: Material(
        color: color ?? c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(Space.xl),
            child: child,
          ),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.icon, this.onTap});
  final String text;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.mist,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.l,
            vertical: Space.s + 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: c.primary),
                const SizedBox(width: Space.s),
              ],
              Text(
                text,
                style: Theme.of(context).textTheme.labelLarge!
                    .copyWith(fontSize: 13.5, color: c.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty and unavailable states: say what is missing and what to do.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.action,
  });
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: Space.s),
          Text(body, style: t.bodySmall, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: Space.l), action!],
        ],
      ),
    );
  }
}

/// Bottom sheet with a consistent handle and padding.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: MediaQuery.of(context).disableAnimations
        ? AnimationStyle.noAnimation
        : null,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Space.m, bottom: Space.s),
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: ctx.colors.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Flexible(child: builder(ctx)),
      ],
    ),
  );
}

/// Duration helper that honours the system's reduced-motion setting.
Duration motion(BuildContext context, [Duration d = Motion.base]) =>
    MediaQuery.of(context).disableAnimations ? Duration.zero : d;

/// Five ticks for the five prayers with times beneath. The next prayer's tick
/// is taller. Used inside the prayer panel and on the Prayer screen.
class PrayerTimeline extends StatelessWidget {
  const PrayerTimeline({
    super.key,
    required this.names,
    required this.times,
    required this.nextIndex,
    required this.color,
    required this.quietColor,
  });
  final List<String> names;
  final List<String> times;
  final int? nextIndex;
  final Color color;
  final Color quietColor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        for (var i = 0; i < names.length; i++)
          Expanded(
            child: Semantics(
              label: '${names[i]} ${times[i]}',
              excludeSemantics: true,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: motion(context),
                    width: 3,
                    height: i == nextIndex ? 26 : 14,
                    decoration: BoxDecoration(
                      color: i == nextIndex
                          ? color
                          : quietColor.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: Space.s),
                  Text(
                    names[i],
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: t.labelMedium!.copyWith(
                      color: i == nextIndex ? color : quietColor,
                      fontWeight: i == nextIndex
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    times[i],
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontFamily: AppType.ui,
                      fontSize: 14.5,
                      fontWeight: i == nextIndex
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: i == nextIndex ? color : quietColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A folded page corner for the daily-verse spread: a small detail that makes
/// the field read as a leaf of paper rather than a box.
class FoldCorner extends StatelessWidget {
  const FoldCorner({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(size, size),
        painter: _FoldPainter(c.background, c.paperLow, c.shadow),
      ),
    );
  }
}

class _FoldPainter extends CustomPainter {
  _FoldPainter(this.page, this.under, this.shadow);
  final Color page, under, shadow;
  @override
  void paint(Canvas canvas, Size s) {
    // The page ground shows through the cut corner; the fold leaf is paper.
    final cut = Path()
      ..moveTo(s.width, 0)
      ..lineTo(0, 0)
      ..lineTo(s.width, s.height)
      ..close();
    canvas.drawPath(cut, Paint()..color = page);
    final leaf = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawShadow(leaf, shadow.withValues(alpha: 0.5), 3, false);
    canvas.drawPath(leaf, Paint()..color = under);
  }

  @override
  bool shouldRepaint(_FoldPainter o) => o.page != page || o.under != under;
}

/// The "stop sign" shown above the verse where the reader stopped.
class StopSignBanner extends StatelessWidget {
  const StopSignBanner({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: Space.s),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.m,
        vertical: Space.xs,
      ),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accent.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.front_hand, size: 18, color: c.accentText),
          const SizedBox(width: Space.s),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge!
                .copyWith(color: c.accentText),
          ),
        ],
      ),
    );
  }
}
