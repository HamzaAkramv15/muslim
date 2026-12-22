import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/zakat/zakat.dart';
import '../l10n/app_localizations.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;

enum _Basis { silver, gold, own }

const _codes = [
  'USD',
  'EUR',
  'GBP',
  'SAR',
  'AED',
  'YER',
  'EGP',
  'TRY',
  'PKR',
  'INR',
];

/// A calculator for the one thing the hadith gives numbers for: a minimum held
/// for a full year, and a fortieth (2.5%). Steps run top to bottom and the
/// result stays visible at the bottom. The app has no prices or exchange
/// rates: the user types the price of a gram, or the nisab itself. Nothing is
/// saved.
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _data = loadZakat(rootBundle);
  final _currency = TextEditingController();
  final _minimum = TextEditingController();
  final _gram = TextEditingController();
  final _debts = TextEditingController();
  final _scroll = ScrollController();
  final _rows = <_Row>[_Row()];
  _Basis _basis = _Basis.silver;
  bool _year = false;

  double? _num(TextEditingController c) => parseAmount(c.text);

  @override
  void dispose() {
    _currency.dispose();
    _minimum.dispose();
    _gram.dispose();
    _debts.dispose();
    _scroll.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  String _f(double v) => NumberFormat('#,##0.00', 'en').format(v);

  double? get _nisab => switch (_basis) {
    _Basis.silver => nisabValue(silverNisabGrams, _num(_gram)),
    _Basis.gold => nisabValue(goldNisabGrams, _num(_gram)),
    _Basis.own => _num(_minimum),
  };

  void _clear() => setState(() {
    _currency.clear();
    _minimum.clear();
    _gram.clear();
    _debts.clear();
    for (final r in _rows) {
      r.dispose();
    }
    _rows
      ..clear()
      ..add(_Row());
    _year = false;
    _basis = _Basis.silver;
  });

  void _add(String name, {String? price}) => setState(() {
    final r = _Row();
    r.name.text = name;
    if (price != null) r.unit.text = price;
    _rows.add(r);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final code = currencyCode(_currency.text);
    final cc = code ?? '';
    final any = _rows.any((r) => r.item(_num).value != null);
    final total = totalOf(_rows.map((r) => r.item(_num)));
    final debts = _num(_debts);
    final net = netOf(total, debts);
    final nisab = _nisab;
    final r = computeZakat(
      wealth: any ? net : null,
      minimum: nisab,
      yearPassed: _year,
    );
    final msg = switch (r.outcome) {
      ZakatOutcome.due => l.zakatDue(_f(r.amount), cc),
      ZakatOutcome.belowMinimum => l.zakatBelow,
      ZakatOutcome.yearNotPassed => l.zakatYear,
      ZakatOutcome.needNumbers => l.zakatNeed,
    };
    final metal = _basis == _Basis.gold
        ? l.zakatGramPriceGold
        : l.zakatGramPriceSilver;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.only(bottom: Space.l),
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
                _step(l.zakatStepCurrency, 'zakat_chest', [
                  Wrap(
                    spacing: Space.s,
                    runSpacing: Space.xs,
                    children: [
                      for (final k in _codes)
                        ChoiceChip(
                          label: Text(k),
                          selected: code == k,
                          onSelected: (_) => setState(() => _currency.text = k),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.s),
                  TextField(
                    key: const Key('zakat-currency'),
                    controller: _currency,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 3,
                    decoration: InputDecoration(
                      labelText: l.zakatOtherCode,
                      counterText: '',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ]),
                _step(l.zakatStepNisab, 'zakat_gold', [
                  Wrap(
                    key: const Key('zakat-basis'),
                    spacing: Space.s,
                    runSpacing: Space.xs,
                    children: [
                      for (final (b, label) in [
                        (_Basis.silver, l.zakatBasisSilver),
                        (_Basis.gold, l.zakatBasisGold),
                        (_Basis.own, l.zakatBasisOwn),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: _basis == b,
                          onSelected: (_) => setState(() => _basis = b),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.m),
                  if (_basis == _Basis.own)
                    TextField(
                      key: const Key('zakat-minimum'),
                      controller: _minimum,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l.zakatMinimumLabel,
                        suffixText: cc,
                      ),
                      onChanged: (_) => setState(() {}),
                    )
                  else ...[
                    TextField(
                      key: const Key('zakat-gram'),
                      controller: _gram,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: metal,
                        suffixText: cc,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    if (nisab != null) ...[
                      const SizedBox(height: Space.s),
                      Text(
                        l.zakatNisabIs(
                          (_basis == _Basis.gold
                                  ? goldNisabGrams
                                  : silverNisabGrams)
                              .toStringAsFixed(0),
                          _f(_num(_gram)!),
                          _f(nisab),
                          cc,
                        ),
                        key: const Key('zakat-nisab'),
                        style: t.titleSmall,
                      ),
                    ],
                  ],
                  const SizedBox(height: Space.s),
                  Text(l.zakatBasisNote, style: t.bodySmall),
                ]),
                _step(l.zakatStepOwn, 'zakat_bag', [
                  Text(l.zakatAddLabel, style: t.labelMedium),
                  const SizedBox(height: Space.xs),
                  Wrap(
                    spacing: Space.s,
                    runSpacing: Space.xs,
                    children: [
                      _preset('cash', l.zakatPresetCash),
                      _preset('savings', l.zakatPresetSavings),
                      _preset(
                        'gold',
                        l.zakatPresetGold,
                        price: _basis == _Basis.gold ? _gram.text : null,
                      ),
                      _preset(
                        'silver',
                        l.zakatPresetSilver,
                        price: _basis == _Basis.silver ? _gram.text : null,
                      ),
                      _preset('trade', l.zakatPresetTrade),
                      _preset('shares', l.zakatPresetShares),
                      _preset('owed', l.zakatPresetOwed),
                    ],
                  ),
                  const SizedBox(height: Space.s),
                  Text(l.zakatOwnHint, style: t.bodySmall),
                ], plain: true),
                for (var i = 0; i < _rows.length; i++) _rowFields(l, i, cc),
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
                _step(l.zakatStepDebts, 'zakat_give', [
                  TextField(
                    key: const Key('zakat-debts'),
                    controller: _debts,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l.zakatDebtsLabel,
                      helperText: l.zakatDebtsHelp,
                      helperMaxLines: 3,
                      suffixText: cc,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ]),
                _step(l.zakatStepYear, 'zakat_year', [
                  Row(
                    children: [
                      Expanded(
                        child: Text(l.zakatYearLabel, style: t.titleSmall),
                      ),
                      Switch(
                        key: const Key('zakat-year'),
                        value: _year,
                        onChanged: (v) => setState(() => _year = v),
                      ),
                    ],
                  ),
                  Text(l.zakatYearHelp, style: t.bodySmall),
                ]),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l),
                  child: TextButton.icon(
                    key: const Key('zakat-clear'),
                    onPressed: _clear,
                    icon: const Icon(Icons.restart_alt),
                    label: Text(l.zakatClear),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.m,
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
          ),
          _ResultBar(
            lines: [
              if (any) l.zakatLineTotal(_f(total), cc),
              if (any && (debts ?? 0) > 0) l.zakatLineDebts(_f(debts!), cc),
              if (any && (debts ?? 0) > 0) l.zakatLineNet(_f(net), cc),
              if (nisab != null) l.zakatLineNisab(_f(nisab), cc),
            ],
            message: msg,
            due: r.outcome == ZakatOutcome.due,
            dueLabel: l.zakatDueLabel,
            amount: '${_f(r.amount)} $cc'.trim(),
            totalKeyText: l.zakatTotal(_f(total), cc),
          ),
        ],
      ),
    );
  }

  Widget _preset(String id, String label, {String? price}) => ActionChip(
    key: Key('zakat-preset-$id'),
    label: Text(label),
    avatar: const Icon(Icons.add, size: 16),
    onPressed: () => _add(label, price: (price ?? '').isEmpty ? null : price),
  );

  Widget _step(
    String title,
    String art,
    List<Widget> children, {
    bool plain = false,
  }) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.xs,
      ),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Art(art, 40),
                const SizedBox(width: Space.m),
                Expanded(child: Text(title, style: t.titleMedium)),
              ],
            ),
            const SizedBox(height: Space.m),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _rowFields(AppLocalizations l, int i, String code) {
    final r = _rows[i];
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final v = r.item(_num);
    final sum = v.value;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.xs,
      ),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.all(Space.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: Key('zakat-name-$i'),
                    controller: r.name,
                    decoration: InputDecoration(labelText: l.zakatItemName),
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
                    decoration: InputDecoration(labelText: l.zakatItemQuantity),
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
                      suffixText: code,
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
                    '= ${_f(sum)} $code'.trim(),
                    style: t.labelMedium!.copyWith(color: c.ink),
                  ),
                ),
              ),
            ],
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

/// The result, always visible at the bottom of the screen.
class _ResultBar extends StatelessWidget {
  const _ResultBar({
    required this.lines,
    required this.message,
    required this.due,
    required this.dueLabel,
    required this.amount,
    required this.totalKeyText,
  });
  final List<String> lines;
  final String message, dueLabel, amount, totalKeyText;
  final bool due;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Material(
      color: c.panel,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.l,
            Space.m,
            Space.l,
            Space.m,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // kept for tests and screen readers: the listed total as one line
              Offstage(
                child: Text(totalKeyText, key: const Key('zakat-total')),
              ),
              if (lines.isNotEmpty)
                Wrap(
                  spacing: Space.l,
                  runSpacing: 2,
                  children: [
                    for (final x in lines)
                      Text(
                        x,
                        style: t.labelMedium!.copyWith(color: c.onPanelQuiet),
                      ),
                  ],
                ),
              if (due) ...[
                const SizedBox(height: Space.xs),
                Text(dueLabel, style: t.labelLarge!.copyWith(color: c.onPanel)),
                Text(
                  amount,
                  key: const Key('zakat-amount'),
                  style: t.headlineMedium!.copyWith(color: c.accent),
                ),
              ],
              Opacity(
                opacity: due ? 0 : 1,
                child: SizedBox(
                  height: due ? 0 : null,
                  child: Text(
                    message,
                    key: const Key('zakat-result'),
                    style: t.bodyMedium!.copyWith(color: c.onPanel),
                  ),
                ),
              ),
            ],
          ),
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
