import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/design/theme.dart';
import '../features/location/place.dart';
import '../features/qibla/compass.dart';
import '../features/qibla/declination.dart';
import '../features/qibla/qibla.dart';
import '../l10n/app_localizations.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key, required this.place, required this.compass});
  final Place place;
  final CompassSource compass;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final bearing = qiblaBearing(place.latitude, place.longitude);
    final stream = compass.headings;
    final km = distanceToKaabaKm(place.latitude, place.longitude);
    final decl = magneticDeclination(
      place.latitude,
      place.longitude,
      DateTime.now(),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.qiblaTitle), centerTitle: true),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: Image.asset(
                Theme.of(context).brightness == Brightness.dark
                    ? 'assets/images/scenes/kaaba_night.webp'
                    : 'assets/images/scenes/kaaba_cream_page.webp',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                Space.xl + Space.s,
                Space.page,
                Space.xl,
              ),
              children: [
                Center(
                  child: stream == null
                      ? CompassDial(bearing: bearing, heading: 0)
                      : StreamBuilder<double?>(
                          stream: stream,
                          builder: (_, snap) => CompassDial(
                            bearing: bearing,
                            heading: snap.data == null
                                ? 0
                                : (trueHeading(
                                        magnetic: snap.data!,
                                        declination: decl,
                                      ) ??
                                      snap.data!),
                          ),
                        ),
                ),
                const SizedBox(height: Space.l),
                if (bearing != null)
                  Center(
                    child: Text(
                      l.qiblaBearing(bearing.toStringAsFixed(1)),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                const SizedBox(height: Space.xs),
                Center(child: Text(l.qiblaDistance(km.toStringAsFixed(0)))),
                const SizedBox(height: Space.m),
                Text(
                  stream == null
                      ? l.qiblaNoCompass
                      : decl == null
                      ? l.qiblaMagneticWarning
                      : l.qiblaDeclinationNote(decl.toStringAsFixed(1)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall!
                      .copyWith(color: c.quiet),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dial that rotates with the device heading; the gold needle points to Qibla.
class CompassDial extends StatefulWidget {
  const CompassDial({super.key, required this.bearing, required this.heading});
  final double? bearing;
  final double heading;

  @override
  State<CompassDial> createState() => _CompassDialState();
}

class _CompassDialState extends State<CompassDial> {
  // Heading kept unwrapped so the dial turns the short way round (359 to 1
  // is a 2 degree turn, not a 358 degree spin).
  late double _h = widget.heading;

  @override
  void didUpdateWidget(CompassDial old) {
    super.didUpdateWidget(old);
    var d = (widget.heading - _h) % 360;
    if (d > 180) d -= 360;
    _h += d;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: widget.bearing == null
          ? null
          : 'Qibla ${widget.bearing!.toStringAsFixed(0)}°',
      child: SizedBox(
        width: 300,
        height: 300,
        // The arrow swings from north to the Qibla once when the page opens;
        // afterwards the dial follows the device heading smoothly.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: reduce ? Duration.zero : const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (_, sweep, __) => TweenAnimationBuilder<double>(
            tween: Tween(end: _h),
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 220),
            builder: (_, h, __) => CustomPaint(
              painter: _DialPainter(
                bearing: widget.bearing == null
                    ? null
                    : widget.bearing! * sweep,
                heading: h,
                gold: c.accent,
                green: c.primary,
                ink: c.ink,
                face: c.surface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.bearing,
    required this.heading,
    required this.gold,
    required this.green,
    required this.ink,
    required this.face,
  });
  final double? bearing;
  final double heading;
  final Color gold, green, ink, face;

  void _text(
    Canvas canvas,
    String t,
    Offset at,
    double size,
    Color color, {
    FontWeight w = FontWeight.w500,
    double rotate = 0,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontFamily: AppType.ui,
          fontSize: size,
          color: color,
          fontWeight: w,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(rotate);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    Offset at(double deg, double rad) {
      final a = (deg - heading) * math.pi / 180;
      return c + Offset(math.sin(a), -math.cos(a)) * rad;
    }

    canvas.drawCircle(c, r, Paint()..color = face.withValues(alpha: 0.55));
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = gold
      ..strokeWidth = 1.6;
    canvas.drawCircle(c, r, ring);
    canvas.drawCircle(c, r - 52, ring..strokeWidth = 1);
    canvas.drawCircle(c, r - 58, ring..color = gold.withValues(alpha: 0.5));
    final tick = Paint()
      ..color = gold
      ..strokeWidth = 1;
    for (var d = 0; d < 360; d += 5) {
      final long = d % 30 == 0;
      canvas.drawLine(
        at(d.toDouble(), r - (long ? 14 : 7)),
        at(d.toDouble(), r),
        tick,
      );
    }
    for (var d = 30; d < 360; d += 30) {
      if (d % 90 == 0) continue;
      _text(
        canvas,
        '$d',
        at(d.toDouble(), r - 30),
        12,
        ink,
        rotate: (d - heading) * math.pi / 180,
      );
    }
    const names = {0: 'N', 90: 'E', 180: 'S', 270: 'W'};
    names.forEach((d, n) {
      _text(canvas, n, at(d.toDouble(), r - 30), 19, ink, w: FontWeight.w700);
    });
    // Compass star points between the letters.
    for (final d in [0.0, 90.0, 180.0, 270.0]) {
      final tipPath = Path()
        ..moveTo(at(d, r - 56).dx, at(d, r - 56).dy)
        ..lineTo(at(d + 90, 10).dx, at(d + 90, 10).dy)
        ..lineTo(at(d - 90, 10).dx, at(d - 90, 10).dy)
        ..close();
      canvas.drawPath(
        tipPath,
        Paint()..color = gold.withValues(alpha: d == 0 ? 0.9 : 0.5),
      );
    }
    if (bearing != null) {
      // Qibla arrow: a long green shaft from the hub to the ring, with the
      // Kaaba mark at its tip, so the direction reads at a glance.
      final tipPos = at(bearing!, r - 66);
      final base = at(bearing!, 18);
      final shaft = Paint()
        ..color = green
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(c, tipPos, shaft);
      final head = at(bearing!, r - 92);
      final hl = head + (at(bearing! - 90, 13) - c);
      final hr = head + (at(bearing! + 90, 13) - c);
      canvas.drawPath(
        Path()
          ..moveTo(tipPos.dx, tipPos.dy)
          ..lineTo(hl.dx, hl.dy)
          ..lineTo(hr.dx, hr.dy)
          ..close(),
        Paint()..color = green,
      );
      canvas.drawCircle(base, 0, Paint());
      // Kaaba mark at the tip (drawn upright, outside the arrow head).
      final kc = at(bearing!, r - 44);
      final k = Rect.fromCenter(center: kc, width: 34, height: 34);
      canvas.drawRRect(
        RRect.fromRectAndRadius(k, const Radius.circular(4)),
        Paint()..color = face,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(k, const Radius.circular(4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = gold
          ..strokeWidth = 1.5,
      );
      final cube = Rect.fromCenter(center: kc, width: 22, height: 22);
      canvas.drawRRect(
        RRect.fromRectAndRadius(cube, const Radius.circular(2)),
        Paint()..color = const Color(0xFF14211A),
      );
      canvas.drawRect(
        Rect.fromLTWH(cube.left, cube.top + 6, cube.width, 3.5),
        Paint()..color = gold,
      );
    }
    // Hub.
    canvas.drawCircle(c, 9, Paint()..color = green);
    canvas.drawCircle(c, 4, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(_DialPainter o) =>
      o.heading != heading || o.bearing != bearing || o.gold != gold;
}
