import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Illustrated header: an owner-supplied scene (see docs/design/assets.md)
/// that fades into the page colour at its lower edge. The scene is mood art
/// only and is hidden from screen readers.
class SceneHeader extends StatelessWidget {
  const SceneHeader({
    super.key,
    required this.image,
    this.height = 280,
    this.child,
    this.alignment = Alignment.center,
    this.fadeTo,
    this.scrim = 0.0,
    this.fadeStart = 0.55,
    this.fadeAtTop = false,
  });
  final bool fadeAtTop;
  final double fadeStart;
  final String image;
  final double height;
  final Widget? child;
  final Alignment alignment;

  /// Colour the image fades into; defaults to the page background.
  final Color? fadeTo;

  /// 0..1 dark veil over the image, for light text on a bright scene.
  final double scrim;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final to = fadeTo ?? c.background;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: _SettleZoom(
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                alignment: alignment,
                gaplessPlayback: true,
                cacheWidth: 1080,
                // A picture that is not decoded yet fades in instead of popping.
                frameBuilder: (context, child, frame, sync) {
                  if (sync || MediaQuery.of(context).disableAnimations) {
                    return child;
                  }
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOut,
                    child: child,
                  );
                },
              ),
            ),
          ),
          if (scrim > 0)
            ColoredBox(color: const Color(0xFF0B1A12).withValues(alpha: scrim)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: fadeAtTop ? Alignment.bottomCenter : Alignment.topCenter,
                end: fadeAtTop ? Alignment.topCenter : Alignment.bottomCenter,
                stops: [0.0, fadeStart, 1.0],
                colors: [
                  to.withValues(alpha: 0),
                  to.withValues(alpha: 0.0),
                  to,
                ],
              ),
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}

/// Thin line with a small eight-point star in the middle (section divider).
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key, this.color, this.width = 220});
  final Color? color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Center(
        child: CustomPaint(
          size: Size(width, 18),
          painter: _DividerPainter(color ?? c.accent),
        ),
      ),
    );
  }
}

class _DividerPainter extends CustomPainter {
  _DividerPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.center(Offset.zero);
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, mid.dy), Offset(mid.dx - 16, mid.dy), line);
    canvas.drawLine(
      Offset(mid.dx + 16, mid.dy),
      Offset(size.width, mid.dy),
      line,
    );
    final star = Path();
    for (var i = 0; i < 16; i++) {
      final r = i.isEven ? 8.0 : 4.0;
      final a = i * math.pi / 8 - math.pi / 2;
      final p = mid + Offset(math.cos(a), math.sin(a)) * r;
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    star.close();
    canvas.drawPath(star, Paint()..color = color);
    canvas.drawCircle(mid, 1.8, Paint()..color = const Color(0xFFF4EBDA));
    for (final dx in [-22.0, 22.0]) {
      final d = Path()
        ..moveTo(mid.dx + dx, mid.dy - 3)
        ..lineTo(mid.dx + dx + 3, mid.dy)
        ..lineTo(mid.dx + dx, mid.dy + 3)
        ..lineTo(mid.dx + dx - 3, mid.dy)
        ..close();
      canvas.drawPath(d, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_DividerPainter o) => o.color != color;
}

/// Card with a soft cream surface, a hairline border and optional gold
/// corner flourishes, as in the target mockup.
class CreamCard extends StatefulWidget {
  const CreamCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.l),
    this.onTap,
    this.radius = 22.0,
    this.color,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color? color;

  @override
  State<CreamCard> createState() => _CreamCardState();
}

class _CreamCardState extends State<CreamCard> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.radius),
      side: BorderSide(color: c.line),
    );
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !reduce ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: dark
                ? const []
                : [
                    BoxShadow(
                      color: c.shadow.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: Material(
            color: widget.color ?? c.surface,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small honest badge: shows where an item stands in review.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.text, {super.key, this.icon = Icons.hourglass_empty});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.mist,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: c.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.accentText),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: c.accentText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum NavGlyph { home, quran, learn, prayer, worship, library }

/// Line icons drawn in code (crisp at any size), after the mockup's set.
class NavIcon extends StatelessWidget {
  const NavIcon(this.glyph, {super.key, required this.color, this.size = 26});
  final NavGlyph glyph;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _NavPainter(glyph, color),
    ),
  );
}

class _NavPainter extends CustomPainter {
  _NavPainter(this.g, this.color);
  final NavGlyph g;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 24;
    canvas.scale(u);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Path path = Path();
    switch (g) {
      case NavGlyph.home:
        path
          ..moveTo(3, 21)
          ..lineTo(3, 11)
          ..cubicTo(3, 8, 9, 6, 12, 2)
          ..cubicTo(15, 6, 21, 8, 21, 11)
          ..lineTo(21, 21)
          ..close()
          ..moveTo(9.5, 21)
          ..lineTo(9.5, 14.5)
          ..cubicTo(9.5, 12.8, 12, 11.5, 12, 11.5)
          ..cubicTo(12, 11.5, 14.5, 12.8, 14.5, 14.5)
          ..lineTo(14.5, 21);
      case NavGlyph.quran:
        path
          ..moveTo(12, 6)
          ..cubicTo(9, 4, 5.5, 4, 2.5, 5)
          ..lineTo(2.5, 17)
          ..cubicTo(5.5, 16, 9, 16, 12, 18)
          ..cubicTo(15, 16, 18.5, 16, 21.5, 17)
          ..lineTo(21.5, 5)
          ..cubicTo(18.5, 4, 15, 4, 12, 6)
          ..moveTo(12, 6)
          ..lineTo(12, 18)
          ..moveTo(7, 21)
          ..lineTo(12, 18)
          ..lineTo(17, 21);
      case NavGlyph.learn:
        path
          ..moveTo(12, 4)
          ..lineTo(22, 9)
          ..lineTo(12, 14)
          ..lineTo(2, 9)
          ..close()
          ..moveTo(6, 11.5)
          ..lineTo(6, 16)
          ..cubicTo(6, 18, 18, 18, 18, 16)
          ..lineTo(18, 11.5)
          ..moveTo(22, 9)
          ..lineTo(22, 15);
      case NavGlyph.prayer:
        path
          ..moveTo(2, 18)
          ..lineTo(22, 18)
          ..moveTo(6, 18)
          ..cubicTo(6, 13, 18, 13, 18, 18)
          ..moveTo(12, 6)
          ..lineTo(12, 9)
          ..moveTo(4.5, 9.5)
          ..lineTo(6.5, 11.5)
          ..moveTo(19.5, 9.5)
          ..lineTo(17.5, 11.5)
          ..moveTo(4, 21.5)
          ..lineTo(20, 21.5);
      case NavGlyph.worship:
        // A crescent with a small star: the day's worship in one place.
        path = Path.combine(
          PathOperation.difference,
          Path()..addOval(const Rect.fromLTWH(3, 3, 17, 17)),
          Path()..addOval(const Rect.fromLTWH(8, 1.5, 15, 15)),
        );
        path
          ..moveTo(18.5, 15)
          ..lineTo(18.5, 21)
          ..moveTo(15.5, 18)
          ..lineTo(21.5, 18);
      case NavGlyph.library:
        path
          ..addRRect(RRect.fromLTRBR(3, 14, 21, 20, const Radius.circular(1.5)))
          ..addRRect(
            RRect.fromLTRBR(4.5, 8.5, 19.5, 14, const Radius.circular(1.5)),
          )
          ..addRRect(
            RRect.fromLTRBR(3.5, 3, 18.5, 8.5, const Radius.circular(1.5)),
          )
          ..moveTo(15, 14)
          ..lineTo(15, 17.5)
          ..lineTo(16.5, 16.5)
          ..lineTo(18, 17.5)
          ..lineTo(18, 14);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_NavPainter o) => o.color != color || o.g != g;
}

/// Surah title plate: cream card, double gold line with notched inner corners
/// and a faint rosette, after the owner's Quran mockup (docs/design).
class SurahCartouche extends StatelessWidget {
  const SurahCartouche({super.key, required this.child, this.onTap});
  final Widget child;

  /// Optional: tapping the plate (used to offer playing the whole surah).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.accent.withValues(alpha: 0.7), width: 1.2),
        boxShadow: dark
            ? const []
            : [
                BoxShadow(
                  color: c.shadow.withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: CustomPaint(
            painter: _CartouchePainter(c.accent),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: Space.xl,
                horizontal: Space.xl,
              ),
              child: Stack(
                children: [
                  SizedBox(width: double.infinity, child: child),
                  if (onTap != null)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Icon(
                        Icons.play_circle_outline,
                        size: 22,
                        color: c.accent,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartouchePainter extends CustomPainter {
  _CartouchePainter(this.gold);
  final Color gold;
  @override
  void paint(Canvas canvas, Size size) {
    const inset = 8.0, r = 12.0;
    final l = inset,
        t = inset,
        rt = size.width - inset,
        b = size.height - inset;
    // Inner frame with concave (notched) corners.
    final path = Path()
      ..moveTo(l + r, t)
      ..lineTo(rt - r, t)
      ..arcToPoint(
        Offset(rt, t + r),
        radius: const Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(rt, b - r)
      ..arcToPoint(
        Offset(rt - r, b),
        radius: const Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(l + r, b)
      ..arcToPoint(
        Offset(l, b - r),
        radius: const Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(l, t + r)
      ..arcToPoint(
        Offset(l + r, t),
        radius: const Radius.circular(r),
        clockwise: false,
      )
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = gold.withValues(alpha: 0.75),
    );
    // Faint rosette behind the text.
    final c = size.center(Offset.zero);
    final rose = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = gold.withValues(alpha: 0.13);
    for (var k = 0; k < 2; k++) {
      final star = Path();
      final rad = k == 0 ? 78.0 : 56.0;
      for (var i = 0; i < 32; i++) {
        final rr = i.isEven ? rad : rad * 0.72;
        final a = i * math.pi / 16 - math.pi / 2 + k * math.pi / 16;
        final p = c + Offset(math.cos(a), math.sin(a)) * rr;
        i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      star.close();
      canvas.drawPath(star, rose);
    }
    canvas.drawCircle(c, 90, rose);
  }

  @override
  bool shouldRepaint(_CartouchePainter o) => o.gold != gold;
}

/// Kept for compatibility: content is shown immediately. Staggered fade-ins
/// were removed because they made content flicker while scrolling and when
/// switching tabs. Calm motion lives in page transitions and in feedback to
/// the user's own taps.
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.dy = 0,
  });
  final Widget child;
  final Duration delay;
  final double dy;
  @override
  Widget build(BuildContext context) => child;
}

Widget cascade(int index, Widget child, {int max = 8}) => child;

/// The scene picture fades in softly once it has decoded, so a header never
/// pops in. No movement, no repeat.
class _SettleZoom extends StatelessWidget {
  const _SettleZoom({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

/// The owner's lantern and crescent artwork (assets/images/season), shown
/// next to the Ramadan greeting only.
class RamadanMark extends StatelessWidget {
  const RamadanMark({super.key, this.height = 34});
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/season/lantern.png',
          height: height,
          filterQuality: FilterQuality.medium,
        ),
        SizedBox(width: height * 0.12),
        Image.asset(
          'assets/images/season/crescent.png',
          height: height * 0.9,
          filterQuality: FilterQuality.medium,
        ),
      ],
    ),
  );
}
