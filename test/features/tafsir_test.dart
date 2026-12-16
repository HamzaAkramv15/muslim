import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/tafsir/tafsir_store.dart';

void main() {
  test('URL pins the dataset commit and addresses one verse', () {
    expect(
      tafsirUrl('en-al-jalalayn', 2, 255).toString(),
      'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@$tafsirCommit/tafsir/en-al-jalalayn/2/255.json',
    );
    expect(tafsirCommit, matches(RegExp(r'^[0-9a-f]{40}$')));
  });

  test('parses the verse text and treats empty or odd files as no text', () {
    expect(
      parseTafsir('{"text":" Allah ... ","ayah":"1","surah":"1"}'),
      'Allah ...',
    );
    expect(parseTafsir('{"text":"  "}'), isNull);
    expect(parseTafsir('[]'), isNull);
  });

  test(
    'English readers see English books first, Arabic readers Arabic first',
    () {
      expect(editionsFor('en').first.lang, 'en');
      expect(editionsFor('ar').first.slug, 'ar-tafsir-muyassar');
      expect(editionsFor('en').length, tafsirEditions.length);
      expect(
        {for (final e in tafsirEditions) e.slug}.length,
        tafsirEditions.length,
      );
    },
  );
}
