import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/hadith/hadith_data.dart';

HadithBook bundled(String id) => parseMergedBook(
  File('assets/data/hadith/$id.json').readAsStringSync(),
  expectedSha256: File('assets/data/hadith/$id.sha256').readAsStringSync(),
);

void main() {
  test('Nawawi: 42 hadith numbered 1..42 with Arabic and English', () {
    final b = bundled('nawawi');
    expect(
      [for (final h in b.entries) h.number],
      [for (var i = 1; i <= 42; i++) i],
    );
    expect(b.entries.every((h) => RegExp(r'[؀-ۿ]').hasMatch(h.arabic)), isTrue);
    expect(b.entries.every((h) => h.english.isNotEmpty), isTrue);
    expect(
      b.entries.first.arabic,
      contains('إنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ'),
    );
    expect(
      b.entries.first.english,
      contains('intention'.substring(0, 5)),
    ); // "inten"
  });

  test('Qudsi and Dehlawi load with their own numbering', () {
    expect(bundled('qudsi').entries.length, 40);
    expect(bundled('dehlawi').entries, isNotEmpty);
  });

  test('a changed bundled file is refused, never shown partially', () {
    final raw = File('assets/data/hadith/nawawi.json').readAsStringSync();
    final sha = File('assets/data/hadith/nawawi.sha256').readAsStringSync();
    expect(
      () =>
          parseMergedBook(raw.replaceFirst('عَنْ', 'عن'), expectedSha256: sha),
      throwsA(isA<HadithDataError>()),
    );
  });

  test('manifest pins a commit, https URLs and a sha256 for every large file', () {
    final m = jsonDecode(
      File('assets/data/hadith_manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(m['commit'], matches(RegExp(r'^[0-9a-f]{40}$')));
    final books = (m['books'] as List)
        .cast<Map<String, dynamic>>()
        .map(DownloadableBook.fromJson)
        .toList();
    expect(
      books.map((b) => b.id),
      containsAll([
        'bukhari',
        'muslim',
        'abudawud',
        'tirmidhi',
        'nasai',
        'ibnmajah',
        'malik',
      ]),
    );
    for (final b in books) {
      for (final f in [b.arabic, b.english]) {
        expect(
          f.url,
          startsWith(
            'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@${m['commit']}/',
          ),
        );
        expect(f.sha256.length, 64);
        expect(f.bytes, greaterThan(100000));
      }
    }
  });

  test('fractional hadith numbers like 3.1 are kept, not rejected', () {
    final ar = jsonEncode({
      'hadiths': [
        {
          'hadithnumber': 3,
          'text': 'ثلاثة',
          'grades': [],
          'reference': {'book': 1, 'hadith': 3},
        },
        {
          'hadithnumber': 3.1,
          'text': 'ثلاثة ونصف',
          'grades': [],
          'reference': {'book': 1, 'hadith': 3.1},
        },
      ],
    });
    final b = parseEditions(
      id: 't',
      name: 'T',
      nameAr: 'ت',
      sections: {1: 'S'},
      arabicJson: ar,
      englishJson: jsonEncode({'hadiths': []}),
    );
    expect([for (final e in b.entries) e.numberLabel], ['3', '3.1']);
  });

  test(
    'editions merge by hadith number and keep grades with their authority',
    () {
      final ar = jsonEncode({
        'hadiths': [
          {
            'hadithnumber': 0,
            'text': 'x',
            'reference': {'book': 0, 'hadith': 0},
          },
          {
            'hadithnumber': 1,
            'text': 'عربي',
            'grades': [],
            'reference': {'book': 1, 'hadith': 1},
          },
          {
            'hadithnumber': 2,
            'text': 'اثنان',
            'grades': [],
            'reference': {'book': 1, 'hadith': 2},
          },
        ],
      });
      final en = jsonEncode({
        'hadiths': [
          {
            'hadithnumber': 2,
            'text': 'Two',
            'grades': [
              {'name': 'Al-Albani', 'grade': 'Sahih'},
            ],
            'reference': {'book': 1, 'hadith': 2},
          },
        ],
      });
      final b = parseEditions(
        id: 't',
        name: 'T',
        nameAr: 'ت',
        sections: {1: 'S'},
        arabicJson: ar,
        englishJson: en,
      );
      expect(b.entries.length, 2);
      expect(b.entries[0].english, '');
      expect(b.entries[1].english, 'Two');
      expect(b.entries[1].grades.single.by, 'Al-Albani');
      expect(b.entries[1].grades.single.grade, 'Sahih');
    },
  );
}
