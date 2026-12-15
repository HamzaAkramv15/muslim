import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'reciters.dart';

class DownloadError implements Exception {
  DownloadError(this.message);
  final String message;
  @override
  String toString() => 'DownloadError: $message';
}

/// Downloads recitation files for offline use. Files are written to `.part`
/// and renamed only when complete, so an interrupted download never leaves a
/// file that looks valid. The CDN publishes no checksums, so the check is
/// HTTP 200 plus a body whose length equals Content-Length.
class AudioDownloader {
  AudioDownloader({required this.client, required this.root});
  final http.Client client;
  final Directory root;

  /// Ayah numbers of [surah] already on the device for [r], from ONE directory
  /// listing (the player used to check hundreds of files one by one).
  Set<int> downloadedAyat(Reciter r, int surah) {
    final dir = Directory(p.join(root.path, r.id));
    if (!dir.existsSync()) return const {};
    final out = <int>{};
    final prefix = '${surah}_';
    for (final e in dir.listSync(followLinks: false)) {
      final name = p.basename(e.path);
      if (name.startsWith(prefix) && name.endsWith('.mp3')) {
        final n = int.tryParse(name.substring(prefix.length, name.length - 4));
        if (n != null) out.add(n);
      }
    }
    return out;
  }

  File fileFor(Reciter r, int surah, [int? ayah]) => File(p.join(
      root.path,
      r.id,
      ayah == null ? '$surah.mp3' : '${surah}_$ayah.mp3'));

  List<File> _filesOf(Reciter r, Map<int, int> counts, int surah) =>
      r.canHighlightAyah
          ? [for (var a = 1; a <= counts[surah]!; a++) fileFor(r, surah, a)]
          : [fileFor(r, surah)];

  bool isSurahDownloaded(Reciter r, Map<int, int> counts, int surah) =>
      _filesOf(r, counts, surah).every((f) => f.existsSync());

  Future<void> downloadSurah(
    Reciter r,
    Map<int, int> counts,
    int surah, {
    void Function(int done, int total)? onProgress,
  }) async {
    final files = _filesOf(r, counts, surah);
    var done = 0;
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      if (!file.existsSync()) {
        final url = r.canHighlightAyah
            ? ayahUrl(r, counts, surah, i + 1)
            : surahUrl(r, surah);
        await _fetch(url, file);
      }
      onProgress?.call(++done, files.length);
    }
  }

  Future<void> _fetch(Uri url, File target) async {
    target.parent.createSync(recursive: true);
    final part = File('${target.path}.part');
    try {
      final res = await client.get(url);
      if (res.statusCode != 200) {
        throw DownloadError('HTTP ${res.statusCode} for $url');
      }
      final expected = int.tryParse(res.headers['content-length'] ?? '');
      if (expected != null && expected != res.bodyBytes.length) {
        throw DownloadError(
            'incomplete download for $url (${res.bodyBytes.length} of $expected bytes)');
      }
      if (res.bodyBytes.isEmpty) throw DownloadError('empty body for $url');
      await part.writeAsBytes(res.bodyBytes, flush: true);
      await part.rename(target.path);
    } on DownloadError {
      if (part.existsSync()) part.deleteSync();
      rethrow;
    } catch (e) {
      if (part.existsSync()) part.deleteSync();
      throw DownloadError('failed to download $url: $e');
    }
  }

  Future<int> totalBytes() async {
    if (!root.existsSync()) return 0;
    var n = 0;
    await for (final e in root.list(recursive: true)) {
      if (e is File && e.path.endsWith('.mp3')) n += await e.length();
    }
    return n;
  }

  Future<void> deleteReciter(Reciter r) async {
    final dir = Directory(p.join(root.path, r.id));
    if (dir.existsSync()) await dir.delete(recursive: true);
  }
}
