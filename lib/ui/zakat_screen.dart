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
              Space.page,
              Space.m,
              Space.page,
              Space.s,
            ),
            child: Text(l.zakatIntro, style: t.bodyMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: CreamCard(
              padding: const EdgeInsets.all(Space.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('zakat-currency'),
                    controller: _currency,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 3,
                    decoration: InputDecoration(
                      labelText: l.zakatCurrencyLabel,
                      helperText: l.zakatCurrencyHelp,
                      helperMaxLines: 3,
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
                      helperMaxLines: 4,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: Space.m),
                  for (var i = 0; i < _rows.length; i++) _rowFields(l, i),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const Key('zakat-add'),
                      onPressed: () => setState(() => _rows.add(_Row())),
                      icon: const Icon(Icons.add),
                      label: Text(l.zakatAddItem),
                    ),
                  ),
                  Text(
                    l.zakatTotal(total.toStringAsFixed(2), code ?? ''),
                    key: const Key('zakat-total'),
                    style: t.bodyMedium,
                  ),
                  SwitchListTile(
                    key: const Key('zakat-year'),
                    contentPadding: EdgeInsets.zero,
                    value: _year,
                    onChanged: (v) => setState(() => _year = v),
                    title: Text(l.zakatYearLabel, style: t.bodyMedium),
                  ),
                  const Divider(),
                  Text(
                    msg,
                    key: const Key('zakat-result'),
                    style: r.outcome == ZakatOutcome.due
                        ? t.titleLarge!.copyWith(color: c.primary)
                        : t.bodyMedium,
                  ),
                ],
              ),
            ),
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

  Widget _rowFields(AppLocalizations l, int i) {
    final r = _rows[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.m),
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
                  onPressed: () => setState(() => _rows.removeAt(i).dispose()),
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
                  decoration: InputDecoration(labelText: l.zakatItemValue),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ],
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
