import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

class DayMark {
  const DayMark({
    required this.name,
    required this.timeLabel,
    required this.minutes,
    this.isNext = false,
    this.isSunrise = false,
  });
  final String name;
  final String timeLabel;

  /// Minutes since midnight, local to the place. Drawn to scale.
  final double minutes;
  final bool isNext;
  final bool isSunrise;
}

/// The day drawn to scale: ticks sit at their real clock positions, so the
/// gap between Maghrib and Isha looks short and Dhuhr to Asr looks long. The
/// next prayer's tick is tall and a small dot marks now.
class DayLine extends StatelessWidget {
  const DayLine({
    super.key,
    required this.marks,
    required this.nowMinutes,
    required this.ink,
    required this.quiet,
    required this.accent,
  });
  final List<DayMark> marks;
  final double nowMinutes;
  final Color ink, quiet, accent;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final semantic = marks.map((m) => '${m.name} ${m.timeLabel}').join(', ');
    return Semantics(
      label: semantic,
      excludeSemantics: true,
      child: SizedBox(
        height: 112,
        width: double.infinity,
        child: CustomPaint(
          painter: _DayLinePainter(
            marks: marks,
            now: nowMinutes,
            ink: ink,
            quiet: quiet,
            accent: accent,
            nameStyle: t.labelMedium!,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _DayLinePainter extends CustomPainter {
  _DayLinePainter({
    required this.marks,
    required this.now,
    required this.ink,
    required this.quiet,
    required this.accent,
    required this.nameStyle,
    required this.textDirection,
  });
  final List<DayMark> marks;
  final double now;
  final Color ink, quiet, accent;
  final TextStyle nameStyle;
  final TextDirection textDirection;

  TextPainter _tp(String s, Color color, {double size = 12, FontWeight? w}) =>
      TextPainter(
        text: TextSpan(
          text: s,
          style: nameStyle.copyWith(
            color: color,
            fontSize: size,
            fontWeight: w,
            fontFeatures: const [ui.FontFeature.tabularFigures()],
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    if (marks.isEmpty) return;
    const pad = 22.0;
    final start = marks.first.minutes - 40;
    final end = marks.last.minutes + 40;
    final rtl = textDirection == TextDirection.rtl;
    double x(double m) {
      final f = ((m - start) / (end - start)).clamp(0.0, 1.0);
      final w = size.width - 2 * pad;
      return pad + (rtl ? (1 - f) : f) * w;
    }

    final base = 54.0;
    final xn = x(now);
    final line = Paint()
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    // Elapsed part solid, remaining part fainter.
    final xs = x(start), xe = x(end);
    line.color = quiet.withValues(alpha: 0.35);
    canvas.drawLine(Offset(xs, base), Offset(xe, base), line);
    line.color = ink.withValues(alpha: 0.9);
    canvas.drawLine(Offset(xs, base), Offset(xn, base), line);

    for (var i = 0; i < marks.length; i++) {
      final m = marks[i];
      final mx = x(m.minutes);
      final color = m.isNext ? ink : quiet;
      if (m.isSunrise) {
        canvas.drawCircle(
          Offset(mx, base),
          4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = quiet,
        );
      } else {
        final h = m.isNext ? 30.0 : 16.0;
        canvas.drawLine(
          Offset(mx, base - h),
          Offset(mx, base),
          Paint()
            ..strokeWidth = m.isNext ? 3 : 2
            ..strokeCap = StrokeCap.round
            ..color = color,
        );
      }
      // Names above, times below. Neighbours alternate rows so close ticks
      // (Maghrib and Isha) never touch.
      final upper = i.isEven;
      final name = _tp(m.name, color, w: m.isNext ? FontWeight.w600 : null);
      final ny = upper ? (m.isNext ? base - 52 : base - 40) : base - 56;
      name.paint(
        canvas,
        Offset(mx - name.width / 2, m.isNext ? base - 52 : ny),
      );
      final time = _tp(
        m.timeLabel,
        color,
        size: 12.5,
        w: m.isNext ? FontWeight.w600 : null,
      );
      time.paint(canvas, Offset(mx - time.width / 2, base + (upper ? 10 : 28)));
    }
    canvas.drawCircle(Offset(xn, base), 5.5, Paint()..color = accent);
    canvas.drawCircle(
      Offset(xn, base),
      5.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ink,
    );
  }

  @override
  bool shouldRepaint(_DayLinePainter o) =>
      o.now != now || o.marks != marks || o.ink != ink;
}

/// A row of fine ticks showing how far through something you are. Used
/// instead of a progress bar for reading position.
class VerseTicks extends StatelessWidget {
  const VerseTicks({
    super.key,
    required this.progress,
    required this.color,
    required this.faint,
    this.count = 36,
  });
  final double progress;
  final Color color, faint;
  final int count;

  @override
  Widget build(BuildContext context) {
    final done = (progress.clamp(0.0, 1.0) * count).round();
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              width: 2,
              height: i == done ? 14 : 8,
              margin: const EdgeInsetsDirectional.only(end: 3),
              color: i < done ? color : (i == done ? color : faint),
            ),
        ],
      ),
    );
  }
}
