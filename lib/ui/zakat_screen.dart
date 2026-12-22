import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/zakat/zakat.dart';
import '../l10n/app_localizations.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;

/// A calculator for the one thing the hadith gives numbers for: a minimum held
/// for a full year, and a fortieth (2.5%). The user types the value of that
/// minimum in their own currency; the app converts nothing and gives no ruling
/// on what counts as wealth or on debts. Nothing is saved.
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _data = loadZakat(rootBundle);
  final _currency = TextEditingController();
  final _minimum = TextEditingController();
  final _rows = <_Row>[_Row()];
  bool _year = false;

  double? _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    _currency.dispose();
    _minimum.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final code = currencyCode(_currency.text);
    final total = totalOf(_rows.map((r) => r.item(_num)));
    final r = computeZakat(
      wealth: _rows.any((r) => r.item(_num).value != null) ? total : null,
      minimum: _num(_minimum),
      yearPassed: _year,
    );
    final msg = switch (r.outcome) {
      ZakatOutcome.due => l.zakatDue(r.amount.toStringAsFixed(2), code ?? ''),
      ZakatOutcome.belowMinimum => l.zakatBelow,
      ZakatOutcome.yearNotPassed => l.zakatYear,
      ZakatOutcome.needNumbers => l.zakatNeed,
    };
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.zakatTitle,
            back: true,
            image: dark
                ? 'assets/images/scenes/night_arch_crescent.webp'
                : 'assets/images/scenes/courtyard_arch_mosque.webp',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.l,
              Space.m,
              Space.l,
              Space.s,
            ),
            child: _Tip(text: l.zakatTip),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: CreamCard(
              padding: const EdgeInsets.all(Space.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _Art('zakat_chest', 56),
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: Text(l.zakatCardTitle, style: t.titleMedium),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.m),
                  TextField(
                    key: const Key('zakat-currency'),
                    controller: _currency,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 3,
                    decoration: InputDecoration(
                      labelText: l.zakatCurrencyLabel,
                      helperText: l.zakatCurrencyHelp,
                      helperMaxLines: 4,
                      counterText: '',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: Space.m),
                  TextField(
                    key: const Key('zakat-minimum'),
                    controller: _minimum,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l.zakatMinimumLabel,
                      helperText: l.zakatMinimumHelp,
                      helperMaxLines: 5,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(l.zakatWealthLabel),
          for (var i = 0; i < _rows.length; i++) _rowFields(l, i, code),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.l,
              vertical: Space.xs,
            ),
            child: _DashedButton(
              key: const Key('zakat-add'),
              icon: Icons.add_circle,
              label: l.zakatAddItem,
              onTap: () => setState(() => _rows.add(_Row())),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.l,
              vertical: Space.xs,
            ),
            child: CreamCard(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.l,
                vertical: Space.xs,
              ),
              child: Row(
                children: [
                  _Art('zakat_year', 40),
                  const SizedBox(width: Space.m),
                  Expanded(child: Text(l.zakatYearLabel, style: t.titleSmall)),
                  Switch(
                    key: const Key('zakat-year'),
                    value: _year,
                    onChanged: (v) => setState(() => _year = v),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, 0),
            child: _ResultCard(
              total: l.zakatTotal(total.toStringAsFixed(2), code ?? ''),
              message: msg,
              due: r.outcome == ZakatOutcome.due,
              art: r.outcome == ZakatOutcome.due ? 'zakat_nisab' : 'zakat_calc',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.l,
              Space.page,
              0,
            ),
            child: Text(l.zakatIntro, style: t.bodySmall),
          ),
          SectionTitle(l.zakatSources),
          FutureBuilder<ZakatData>(
            future: _data,
            builder: (context, snap) {
              if (snap.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                );
              }
              final d = snap.data;
              if (d == null) {
                return const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return Column(
                children: [
                  for (final h in d.hadith)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: Space.xs,
                      ),
                      child: GuideHadithCard(h),
                    ),
                ],
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.l,
              Space.page,
              0,
            ),
            child: Text(
              l.zakatNote,
              textAlign: TextAlign.center,
              style: t.labelMedium!.copyWith(color: c.quiet),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowFields(AppLocalizations l, int i, String? code) {
    final r = _rows[i];
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final v = r.item(_num);
    final sum = (v.quantity != null && v.unitValue != null)
        ? (v.quantity! * v.unitValue!).toStringAsFixed(2)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.xs,
      ),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.all(Space.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Art(i.isEven ? 'zakat_bag' : 'zakat_gold', 48),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: Key('zakat-name-$i'),
                          controller: r.name,
                          decoration: InputDecoration(
                            labelText: l.zakatItemName,
                          ),
                        ),
                      ),
                      if (_rows.length > 1)
                        IconButton(
                          tooltip: l.zakatRemoveItem,
                          icon: const Icon(Icons.close),
                          onPressed: () =>
                              setState(() => _rows.removeAt(i).dispose()),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.s),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: Key('zakat-qty-$i'),
                          controller: r.quantity,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l.zakatItemQuantity,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: Space.s),
                      Expanded(
                        child: TextField(
                          key: Key('zakat-val-$i'),
                          controller: r.unit,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l.zakatItemValue,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  if (sum != null) ...[
                    const SizedBox(height: Space.s),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.m,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.sage.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(Radii.field),
                        ),
                        child: Text(
                          '$sum ${code ?? ''}'.trim(),
                          style: t.labelMedium!.copyWith(color: c.ink),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A cropped illustration from the design sheet (decorative only).
class _Art extends StatelessWidget {
  const _Art(this.name, this.size);
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/images/art/$name.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    ),
  );
}

class _Tip extends StatelessWidget {
  const _Tip({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.m),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Radii.field),
        border: Border.all(color: c.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: c.accentText, size: 20),
          const SizedBox(width: Space.s),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _DashedButton extends StatelessWidget {
  const _DashedButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.field),
      onTap: onTap,
      child: CustomPaint(
        painter: _Dash(c.accent),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.m),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: c.accentText, size: 20),
              const SizedBox(width: Space.s),
              Text(label, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dash extends CustomPainter {
  _Dash(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(Radii.field),
        ),
      );
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 5), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.color != color;
}

/// Green band with the total, then the result below it.
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.total,
    required this.message,
    required this.due,
    required this.art,
  });
  final String total, message, art;
  final bool due;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.card),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(Radii.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: c.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: Space.l,
                vertical: Space.m,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      total,
                      key: const Key('zakat-total'),
                      style: t.titleMedium!.copyWith(color: c.onPrimary),
                    ),
                  ),
                  _Art(art, 44),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.l),
              child: Text(
                message,
                key: const Key('zakat-result'),
                textAlign: TextAlign.center,
                style: due
                    ? t.headlineSmall!.copyWith(color: c.accentText)
                    : t.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  final name = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final unit = TextEditingController();

  ZakatItem item(double? Function(TextEditingController) num) =>
      ZakatItem(quantity: num(quantity), unitValue: num(unit));

  void dispose() {
    name.dispose();
    quantity.dispose();
    unit.dispose();
  }
}
