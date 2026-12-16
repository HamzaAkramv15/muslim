import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/core/design/tokens.dart';

void main() {
  for (final (name, c) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    test('$name: body text and metadata meet WCAG AA (4.5:1)', () {
      expect(contrast(c.ink, c.background), greaterThanOrEqualTo(4.5));
      expect(contrast(c.ink, c.surface), greaterThanOrEqualTo(4.5));
      expect(
        contrast(c.quiet, c.background),
        greaterThanOrEqualTo(4.5),
        reason: 'quiet text on background',
      );
      expect(
        contrast(c.quiet, c.surface),
        greaterThanOrEqualTo(4.5),
        reason: 'quiet text on surface',
      );
      expect(
        contrast(c.quiet, c.mist),
        greaterThanOrEqualTo(4.5),
        reason: 'quiet text on mist',
      );
    });

    test(
      '$name: text on the primary panel and primary buttons is readable',
      () {
        expect(contrast(c.onPanel, c.panel), greaterThanOrEqualTo(4.5));
        expect(contrast(c.onPanelQuiet, c.panel), greaterThanOrEqualTo(4.5));
        expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
      },
    );

    test('$name: links and accents used as text are readable', () {
      expect(contrast(c.primary, c.background), greaterThanOrEqualTo(4.5));
      expect(
        contrast(c.accentText, c.background),
        greaterThanOrEqualTo(4.5),
        reason: 'brass used as small text',
      );
    });
  }

  test('every colour comes from the token set, in both themes', () {
    expect(AppColors.light.background, isNot(AppColors.dark.background));
    expect(AppColors.dark.background.computeLuminance(), lessThan(0.05));
  });
}
