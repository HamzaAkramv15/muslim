import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/core/design/theme.dart';
import 'package:muslim/l10n/app_localizations.dart';
import 'package:muslim/ui/zakat_screen.dart';

import '../../support/test_services.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> open(WidgetTester t) async {
    await t.binding.setSurfaceSize(const Size(430, 3200));
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: buildTheme(brightness: Brightness.light, languageCode: 'en'),
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ZakatScreen(),
      ),
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await t.pump(const Duration(milliseconds: 100));
  }

  testWidgets('asks for numbers, then computes a fortieth after a year', (
    t,
  ) async {
    await open(t);
    String result() =>
        t.widget<Text>(find.byKey(const Key('zakat-result'))).data!;
    expect(result(), 'Enter the nisab and at least one amount you own.');
    await t.tap(find.text('I know the value'));
    await t.pump();
    await t.enterText(find.byKey(const Key('zakat-minimum')), '200');
    await t.enterText(find.byKey(const Key('zakat-currency')), 'yer');
    await t.enterText(find.byKey(const Key('zakat-val-0')), '1000');
    await t.pump();
    expect(result(), contains('year'));
    await t.tap(find.byKey(const Key('zakat-year')));
    await t.pump();
    // a second item: 10 grams at 50 a gram adds 500 to the 1000
    await t.tap(find.byKey(const Key('zakat-add')));
    await t.pump();
    await t.enterText(find.byKey(const Key('zakat-qty-1')), '10');
    await t.enterText(find.byKey(const Key('zakat-val-1')), '50');
    await t.pump();
    expect(
      find.text('Total listed: 1,500.00 YER', skipOffstage: false),
      findsOneWidget,
    );
    await t.enterText(find.byKey(const Key('zakat-val-0')), '1000');
    await t.pump();
    expect(result(), 'A fortieth (2.5%) is 37.50 YER.');
    await t.enterText(find.byKey(const Key('zakat-val-0')), '100');
    await t.enterText(find.byKey(const Key('zakat-val-1')), '5');
    await t.pump();
    expect(result(), contains('below the minimum'));
    expect(find.textContaining('twenty dinars'), findsWidgets);
  });

  testWidgets('nisab from the price of a gram, thousands commas, debts', (
    t,
  ) async {
    await open(t);
    await t.tap(find.text('YER'));
    await t.pump();
    // silver is the default basis: 595 g at 10 a gram = 5,950
    await t.enterText(find.byKey(const Key('zakat-gram')), '10');
    await t.pump();
    expect(find.textContaining('Nisab: 595 g'), findsOneWidget);
    expect(find.textContaining('5,950.00 YER'), findsWidgets);
    await t.enterText(find.byKey(const Key('zakat-val-0')), '10,000');
    await t.tap(find.byKey(const Key('zakat-year')));
    await t.pump();
    expect(
      t.widget<Text>(find.byKey(const Key('zakat-result'))).data,
      'A fortieth (2.5%) is 250.00 YER.',
    );
    // debts bring it under the nisab
    await t.enterText(find.byKey(const Key('zakat-debts')), '5,000');
    await t.pump();
    expect(
      t.widget<Text>(find.byKey(const Key('zakat-result'))).data,
      contains('below the minimum'),
    );
  });
}
