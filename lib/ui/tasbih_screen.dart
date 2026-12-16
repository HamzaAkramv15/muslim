import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/tasbih/tasbih_counter.dart';
import '../l10n/app_localizations.dart';

/// A calm tap counter: a gold ring fills towards the target the user chose.
/// No dhikr text is supplied; what to recite is the user's own.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key, this.counter});

  /// Injected in tests; loaded from device storage otherwise.
  final TasbihCounter? counter;

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  TasbihCounter? _c;
  bool _flash = false;

  @override
  void initState() {
    super.initState();
    if (widget.counter != null) {
      _c = widget.counter;
    } else {
      TasbihCounter.load().then((c) {
        if (mounted) setState(() => _c = c);
      });
    }
  }

  Future<void> _tap() async {
    final c = _c!;
    final hit = await c.tap();
    if (hit) {
      HapticFeedback.mediumImpact();
      setState(() => _flash = true);
    } else {
      HapticFeedback.selectionClick();
      setState(() => _flash = c.reached ? _flash : false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final counter = _c;
    final nf = NumberFormat.decimalPattern('en');
    return Scaffold(
      body: counter == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: Space.huge),
              children: [
                PageHeader(
                  title: l.tasbihTitle,
                  back: true,
                  image: 'assets/images/scenes/night_arch_crescent.webp',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.page),
                  child: Text(
                    l.tasbihHint,
                    textAlign: TextAlign.center,
                    style: t.bodyMedium!.copyWith(color: c.quiet),
                  ),
                ),
                const SizedBox(height: Space.xl),
                Center(
                  child: Semantics(
                    button: true,
                    label: '${l.tasbihTap}: ${counter.count}',
                    child: GestureDetector(
                      onTap: _tap,
                      child: SizedBox(
                        width: 270,
                        height: 270,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: counter.progress),
                          duration: motion(
                            context,
                            const Duration(milliseconds: 260),
                          ),
                          curve: Curves.easeOutCubic,
                          builder: (_, p, __) => CustomPaint(
                            painter: _RingPainter(
                              progress: p,
                              done: counter.reached,
                              gold: c.accent,
                              green: c.primary,
                              track: c.line,
                              face: c.surface,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    nf.format(counter.count),
                                    style: AppType('en')
                                        .editorialTitle(c, size: 76),
                                  ),
                                  if (counter.target > 0)
                                    Text(
                                      l.tasbihOf(counter.target),
                                      style: t.labelLarge!.copyWith(
                                        color: c.quiet,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Space.m),
                SizedBox(
                  height: 28,
                  child: Center(
                    child: AnimatedOpacity(
                      opacity: counter.reached ? 1 : 0,
                      duration: motion(context),
                      child: Text(
                        l.tasbihReached,
                        style: t.titleMedium!.copyWith(color: c.accentText),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Space.m),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l),
                  child: CreamCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.tasbihTarget, style: t.titleSmall),
                        const SizedBox(height: Space.s),
                        Wrap(
                          spacing: Space.s,
                          runSpacing: Space.s,
                          children: [
                            for (final v in [...TasbihCounter.presets, 0])
                              ChoiceChip(
                                label: Text(v == 0 ? l.tasbihNoTarget : '$v'),
                                selected: counter.target == v,
                                onSelected: (_) async {
                                  await counter.setTarget(v);
                                  if (mounted) setState(() {});
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Space.m),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.restart_alt),
                    label: Text(l.tasbihReset),
                    onPressed: () async {
                      await counter.reset();
                      if (mounted) setState(() => _flash = false);
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.done,
    required this.gold,
    required this.green,
    required this.track,
    required this.face,
  });
  final double progress;
  final bool done;
  final Color gold, green, track, face;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 10;
    canvas.drawCircle(c, r - 14, Paint()..color = face);
    canvas.drawCircle(
      c,
      r - 14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = gold.withValues(alpha: 0.5),
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, ring..color = track);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        ring..color = done ? green : gold,
      );
    }
    // Small star at the top of the ring.
    final top = c + Offset(0, -r);
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final rad = i.isEven ? 7.0 : 3.0;
      final a = i * math.pi / 4 - math.pi / 2;
      final p = top + Offset(math.cos(a), math.sin(a)) * rad;
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(star..close(), Paint()..color = gold);
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress || o.done != done || o.gold != gold;
}
