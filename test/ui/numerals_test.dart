import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:muslim/ui/labels.dart';

void main() {
  test('latinDigits converts Arabic-Indic and Persian digits only', () {
    expect(latinDigits('١٢:٤٤'), '12:44');
    expect(latinDigits('۱۴ Dec ٢٠٢٦'), '14 Dec 2026');
    expect(latinDigits('Dhuhr 12:44'), 'Dhuhr 12:44');
  });

  test('Arabic locale dates come out with Western digits', () async {
    await initializeDateFormatting('ar');
    final s = latinDigits(
      DateFormat.Hm('ar').format(DateTime(2026, 12, 14, 12, 44)),
    );
    expect(s, '12:44');
  });
}
