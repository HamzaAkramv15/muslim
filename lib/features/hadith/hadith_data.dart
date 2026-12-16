import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show AssetBundle;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// A grading with the authority that gave it. The app never shows a grade
/// without the name next to it.
class HadithGrade {
  const HadithGrade(this.by, this.grade);
  final String by, grade;
}

class HadithEntry {
  const HadithEntry({
    required this.number,
    required this.arabic,
    required this.english,
    required this.grades,
    required this.section,
    required this.numberInSection,
  });

  /// The collection's own numbering. Some books number sub-hadith like 3.1,
  /// so this is a num; show it with [numberLabel].
  final num number;
  final String arabic;
  final String english; // empty when the dataset has none
  final List<HadithGrade> grades;
  final int section; // book/chapter number inside the collection
  final num numberInSection;

  String get numberLabel =>
      number == number.truncate() ? '${number.toInt()}' : '$number';
}

class HadithBook {
  const HadithBook({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.sections,
    required this.entries,
  });
  final String id, name, nameAr;
  final Map<int, String> sections;
  final List<HadithEntry> entries;

  List<HadithEntry> inSection(int s) => [
    for (final e in entries)
      if (e.section == s) e,
  ];

  /// Section numbers that actually contain hadith, in order.
  List<int> get usedSections =>
      ({for (final e in entries) e.section}.toList()..sort());
}

class HadithDataError implements Exception {
  HadithDataError(this.message);
  final String message;
  @override
  String toString() => message;
}

String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

Map<int, String> _sections(Object? raw) => {
  for (final e in (raw as Map? ?? const {}).entries)
    if (int.tryParse('${e.key}') != null) int.parse('${e.key}'): '${e.value}',
};

/// Bundled (small) collection: one merged file plus its checksum. A checksum
/// or shape mismatch is an error, never partial data.
HadithBook parseMergedBook(String raw, {required String expectedSha256}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Hadith data failed its integrity check.');
  }
  final d = jsonDecode(raw) as Map<String, dynamic>;
  final entries = [
    for (final h in (d['hadiths'] as List).cast<Map<String, dynamic>>())
      HadithEntry(
        number: h['n'] as num,
        arabic: h['ar'] as String,
        english: (h['en'] as String?) ?? '',
        grades: [
          for (final g in (h['grades'] as List).cast<Map<String, dynamic>>())
            HadithGrade(g['by'] as String, g['grade'] as String),
        ],
        section: (h['book'] as num).toInt(),
        numberInSection: h['no'] as num,
      ),
  ];
  if (entries.isEmpty || entries.any((e) => e.arabic.trim().isEmpty)) {
    throw HadithDataError('Hadith data is incomplete.');
  }
  return HadithBook(
    id: d['id'] as String,
    name: d['name'] as String,
    nameAr: d['nameAr'] as String,
    sections: _sections(d['sections']),
    entries: entries,
  );
}

/// Downloaded (large) collection: the Arabic and English editions as served,
/// merged by hadith number. Arabic is required, English is optional per item.
HadithBook parseEditions({
  required String id,
  required String name,
  required String nameAr,
  required Map<int, String> sections,
  required String arabicJson,
  required String englishJson,
}) {
  final ar =
      (jsonDecode(arabicJson) as Map<String, dynamic>)['hadiths'] as List;
  final en =
      (jsonDecode(englishJson) as Map<String, dynamic>)['hadiths'] as List;
  final enBy = {
    for (final h in en.cast<Map<String, dynamic>>())
      (h['hadithnumber'] as num): h,
  };
  final entries = <HadithEntry>[];
  for (final h in ar.cast<Map<String, dynamic>>()) {
    final n = h['hadithnumber'] as num;
    if (n < 1) continue;
    final e = enBy[n];
    final grades = (h['grades'] as List?)?.isNotEmpty == true
        ? h['grades'] as List
        : (e?['grades'] as List? ?? const []);
    final ref = h['reference'] as Map<String, dynamic>;
    final arabicText = (h['text'] as String).trim();
    final englishText = ((e?['text'] as String?) ?? '').trim();
    // Some hadith have no Arabic in the dataset; keep them if they have English.
    if (arabicText.isEmpty && englishText.isEmpty) continue;
    entries.add(
      HadithEntry(
        number: n,
        arabic: arabicText,
        english: englishText,
        grades: [
          for (final g in grades.cast<Map<String, dynamic>>())
            HadithGrade(g['name'] as String, g['grade'] as String),
        ],
        section: (ref['book'] as num).toInt(),
        numberInSection: ref['hadith'] as num,
      ),
    );
  }
  if (entries.isEmpty) throw HadithDataError('Hadith data is incomplete.');
  return HadithBook(
    id: id,
    name: name,
    nameAr: nameAr,
    sections: sections,
    entries: entries,
  );
}

class DownloadableBook {
  DownloadableBook(
    this.id,
    this.name,
    this.nameAr,
    this.sections,
    this.arabic,
    this.english,
  );
  final String id, name, nameAr;
  final Map<int, String> sections;
  final PackFile arabic, english;
  int get totalBytes => arabic.bytes + english.bytes;

  static DownloadableBook fromJson(Map<String, dynamic> j) {
    final f = j['files'] as Map<String, dynamic>;
    return DownloadableBook(
      j['id'] as String,
      j['name'] as String,
      j['nameAr'] as String,
      _sections(j['sections']),
      PackFile.fromJson(f['ara']),
      PackFile.fromJson(f['eng']),
    );
  }
}

class PackFile {
  PackFile(this.url, this.bytes, this.sha256);
  final String url, sha256;
  final int bytes;
  static PackFile fromJson(Map<String, dynamic> j) =>
      PackFile(j['url'] as String, j['bytes'] as int, j['sha256'] as String);
}

HadithBook _parseOnIsolate(Map<String, Object?> a) => parseEditions(
  id: a['id'] as String,
  name: a['name'] as String,
  nameAr: a['nameAr'] as String,
  sections: (a['sections'] as Map).cast<int, String>(),
  arabicJson: a['ar'] as String,
  englishJson: a['en'] as String,
);

/// The hadith library: bundled small collections plus on-demand large ones.
class HadithLibrary {
  HadithLibrary({
    required this.bundled,
    required this.downloadable,
    this.root,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final List<HadithBook> bundled;
  final List<DownloadableBook> downloadable;
  final Directory? root; // where downloaded books are kept (null on web)
  final http.Client _client;
  final _loaded = <String, HadithBook>{};

  static Future<HadithLibrary> load(
    AssetBundle bundle, {
    Directory? root,
    http.Client? client,
  }) async {
    final books = <HadithBook>[];
    for (final id in const ['nawawi', 'qudsi', 'dehlawi']) {
      books.add(
        parseMergedBook(
          await bundle.loadString('assets/data/hadith/$id.json'),
          expectedSha256: await bundle.loadString(
            'assets/data/hadith/$id.sha256',
          ),
        ),
      );
    }
    final m = jsonDecode(
      await bundle.loadString('assets/data/hadith_manifest.json'),
    ) as Map<String, dynamic>;
    return HadithLibrary(
      bundled: books,
      downloadable: [
        for (final b in (m['books'] as List).cast<Map<String, dynamic>>())
          DownloadableBook.fromJson(b),
      ],
      root: root,
      client: client,
    );
  }

  File _file(DownloadableBook b, String lang) =>
      File(p.join(root!.path, 'hadith', '${b.id}-$lang.json'));

  bool isDownloaded(DownloadableBook b) =>
      root != null &&
      _file(b, 'ara').existsSync() &&
      _file(b, 'eng').existsSync();

  /// Downloads both editions, refusing any file whose sha256 differs from the
  /// pinned one. A failed or corrupt download leaves nothing behind.
  Future<void> download(
    DownloadableBook b, {
    void Function(double)? onProgress,
  }) async {
    if (root == null)
      throw HadithDataError('Downloads are not available on this platform.');
    final files = [(b.arabic, 'ara'), (b.english, 'eng')];
    var done = 0;
    for (final (pf, lang) in files) {
      final res = await _client
          .get(Uri.parse(pf.url))
          .timeout(const Duration(minutes: 3));
      if (res.statusCode != 200 || sha256Hex(res.bodyBytes) != pf.sha256) {
        throw HadithDataError('Download failed its integrity check.');
      }
      final f = _file(b, lang)..parent.createSync(recursive: true);
      final part = File('${f.path}.part')..writeAsBytesSync(res.bodyBytes);
      part.renameSync(f.path);
      done += pf.bytes;
      onProgress?.call(done / b.totalBytes);
    }
  }

  Future<void> delete(DownloadableBook b) async {
    for (final l in ['ara', 'eng']) {
      final f = _file(b, l);
      if (f.existsSync()) f.deleteSync();
    }
    _loaded.remove(b.id);
  }

  Future<HadithBook> open(DownloadableBook b) async {
    final cached = _loaded[b.id];
    if (cached != null) return cached;
    final ar = _file(b, 'ara').readAsBytesSync(),
        en = _file(b, 'eng').readAsBytesSync();
    if (sha256Hex(ar) != b.arabic.sha256 || sha256Hex(en) != b.english.sha256) {
      await delete(b);
      throw HadithDataError(
        'Stored hadith data failed its integrity check and was removed.',
      );
    }
    final book = await compute(_parseOnIsolate, {
      'id': b.id,
      'name': b.name,
      'nameAr': b.nameAr,
      'sections': b.sections,
      'ar': utf8.decode(ar),
      'en': utf8.decode(en),
    });
    return _loaded[b.id] = book;
  }
}
