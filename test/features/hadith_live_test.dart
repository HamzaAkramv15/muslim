// Network test: downloads Muwatta Malik from the pinned commit, checks the
// sha256 and parses it. Skipped unless run with LIVE=1 (flutter test).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/hadith/hadith_data.dart';

void main() {
  final live = Platform.environment['LIVE'] == '1';
  test(
    'download, verify and open Muwatta Malik',
    () async {
      final m = jsonDecode(
        File('assets/data/hadith_manifest.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final books = (m['books'] as List)
          .cast<Map<String, dynamic>>()
          .map(DownloadableBook.fromJson)
          .toList();
      final id = Platform.environment['BOOK'] ?? 'malik';
      final malik = books.firstWhere((b) => b.id == id);
      final dir = Directory.systemTemp.createTempSync('hadith_live');
      final lib = HadithLibrary(
        bundled: const [],
        downloadable: books,
        root: dir,
      );
      expect(lib.isDownloaded(malik), isFalse);
      await lib.download(malik);
      expect(lib.isDownloaded(malik), isTrue);
      final book = await lib.open(malik);
      // ignore: avoid_print
      print(
        'malik: ${book.entries.length} hadith, sections ${book.usedSections.length}, '
        'first grades ${book.entries.first.grades.length}',
      );
      expect(book.entries.length, greaterThan(1000));
      expect(book.entries.any((e) => e.arabic.isNotEmpty), isTrue);
      dir.deleteSync(recursive: true);
    },
    skip: live ? false : 'set LIVE=1 to run',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
