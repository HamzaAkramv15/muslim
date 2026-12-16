import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../features/calendar/season.dart';
import 'season_scope.dart';
import 'tokens.dart';

/// The page itself: warm paper that drifts slightly darker toward the bottom,
/// with a faint fibre grain. The grain is one small tile generated once in
/// code (no image asset) and repeated; it is skipped when reduced motion or
/// high contrast is requested, and while it is still being made.
class PaperBackdrop extends StatefulWidget {
  const PaperBackdrop({super.key, required this.child});
  final Widget child;

  @override
  State<PaperBackdrop> createState() => _PaperBackdropState();
}

class _PaperBackdropState extends State<PaperBackdrop> {
  static ui.Image? _tile;
  static Color? _tileColor;
  static Future<void>? _making;

  Future<void> _ensure(Color grain) {
    if (_tile != null && _tileColor == grain) return Future.value();
    return _making ??= _make(grain).whenComplete(() => _making = null);
  }

  static Future<void> _make(Color grain) async {
    const size = 192;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    final rnd = math.Random(11); // deterministic: same grain every launch
    final dot = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 1500; i++) {
      dot.color = grain.withValues(alpha: 0.02 + rnd.nextDouble() * 0.05);
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size, rnd.nextDouble() * size),
        0.35 + rnd.nextDouble() * 0.6,
        dot,
      );
    }
    final fibre = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    for (var i = 0; i < 70; i++) {
      fibre.color = grain.withValues(alpha: 0.025 + rnd.nextDouble() * 0.03);
      final x = rnd.nextDouble() * size, y = rnd.nextDouble() * size;
      final a = rnd.nextDouble() * math.pi;
      final l = 4 + rnd.nextDouble() * 9;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + math.cos(a) * l, y + math.sin(a) * l),
        fibre,
      );
    }
    final img = await rec.endRecording().toImage(size, size);
    _tile = img;
    _tileColor = grain;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mq = MediaQuery.of(context);
    final grainOn = !mq.highContrast && !mq.disableAnimations;
    if (grainOn && (_tile == null || _tileColor != c.grain)) {
      _ensure(c.grain).then((_) {
        if (mounted) setState(() {});
      });
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.background, c.paperLow],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Owner-supplied lattice paper, fixed behind every screen. The
          // Mushaf reader and Qibla paint their own opaque pages over it.
          // The paper (lattice picture plus grain) is a static layer of its own:
          // it is painted once and never repainted while content scrolls.
          Positioned.fill(
            child: RepaintBoundary(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    child: Image.asset(
                      SeasonScope.of(context).background(
                            dark:
                                Theme.of(context).brightness == Brightness.dark,
                          ) ??
                          (Theme.of(context).brightness == Brightness.dark
                              ? 'assets/images/frames/bg_app_dark.webp'
                              : 'assets/images/frames/bg_app_light.webp'),
                      fit: BoxFit.cover,
                      cacheWidth: 1080,
                      gaplessPlayback: true,
                    ),
                  ),
                  if (grainOn && _tile != null)
                    CustomPaint(
                      painter: _GrainPainter(_tile!),
                      size: Size.infinite,
                    ),
                ],
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter(this.tile);
  final ui.Image tile;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = ImageShader(
      tile,
      TileMode.repeated,
      TileMode.repeated,
      Matrix4.identity().storage,
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_GrainPainter o) => o.tile != tile;
}

/// A raised surface: the only kind that casts a shadow. Used for sheets and
/// the few things that genuinely sit above the page.
class RaisedSurface extends StatelessWidget {
  const RaisedSurface({
    super.key,
    required this.child,
    this.radius = Radii.card,
    this.padding,
  });
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: dark ? Border.all(color: c.line) : null,
        boxShadow: AppShadows.raised(c, dark: dark),
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
  }
}

/// A recessed field for study material (comparisons, notes): tonal, no border.
class InsetSurface extends StatelessWidget {
  const InsetSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.l),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.mist,
        borderRadius: BorderRadius.circular(Radii.field),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Every page carries its own solid paper. Pages have transparent scaffolds,
/// so without this the page underneath shows through while a page is opening
/// or closing and the two overlap like a ghost.
class PaperPageTransitions extends PageTransitionsBuilder {
  const PaperPageTransitions(this.inner);
  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      PaperBackdrop(child: child),
    );
  }
}

/// A calm page change for Android, Linux, Windows and the web: the new page
/// fades in while drifting a few pixels in from the reading direction, and
/// the page below drifts back a little. It is slower and softer than the
/// default zoom, which made pages seem to pop in and out. iOS and macOS keep
/// the native swipe-back transition.
class CalmPageTransitions extends PageTransitionsBuilder {
  const CalmPageTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 320);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    final enter = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final under = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: Offset(-0.05 * dir, 0),
      ).animate(under),
      child: FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.85).animate(under),
        child: SlideTransition(
          position: Tween(
            begin: Offset(0.08 * dir, 0),
            end: Offset.zero,
          ).animate(enter),
          child: FadeTransition(
            opacity: enter,
            child: PaperBackdrop(child: child),
          ),
        ),
      ),
    );
  }
}
