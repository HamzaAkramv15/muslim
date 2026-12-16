import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/quran/quran_importer.dart';
import 'package:muslim/features/quran/translation_importer.dart';

void main() {
  final quran = importQuran(
    text: File('assets/data/quran-uthmani.txt').readAsStringSync(),
    expectedSha256: File('assets/data/quran-uthmani.sha256')
        .readAsStringSync()
        .trim(),
    ayahCountsBySurah: ayahCountsFromMetadataXml(
      File('assets/data/quran-data.xml').readAsStringSync(),
    ),
  );
  final keys = {for (final a in quran) '${a.surah}:${a.ayah}'};

  final files = Directory('assets/data/translations')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.txt'))
      .toList();

  test('there are translation files to check', () {
    expect(files.length, greaterThanOrEqualTo(10));
  });

  for (final f in files) {
    test(
      '${f.uri.pathSegments.last} maps 1:1 onto the Quran and names its translator',
      () {
        final t = importTranslation(
          text: f.readAsStringSync(),
          expectedVerseKeys: keys,
        );
        expect(t.verses.length, 6236);
        expect(t.meta.translator.trim(), isNotEmpty);
        expect(t.meta.language, isNotEmpty);
        expect(t.meta.id, f.uri.pathSegments.last.replaceAll('.txt', ''));
      },
    );
  }

  test('a translation missing one verse is rejected naming the verse', () {
    final lines = File('assets/data/translations/en.sahih.txt')
        .readAsStringSync()
        .split('\n');
    final i = lines.indexWhere((l) => l.startsWith('2|255|'));
    final broken = [...lines]..removeAt(i);
    expect(
      () => importTranslation(text: broken.join('\n'), expectedVerseKeys: keys),
      throwsA(
        isA<TranslationImportError>().having(
          (e) => e.message,
          'message',
          contains('2:255'),
        ),
      ),
    );
  });

  test('a file without translator metadata is rejected', () {
    final lines = File('assets/data/translations/en.sahih.txt')
        .readAsStringSync()
        .split('\n')
        .where((l) => !l.startsWith('#  Translator:'))
        .join('\n');
    expect(
      () => importTranslation(text: lines, expectedVerseKeys: keys),
      throwsA(isA<TranslationImportError>()),
    );
  });
}
