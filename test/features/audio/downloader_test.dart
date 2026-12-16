import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muslim/features/audio/downloader.dart';
import 'package:muslim/features/audio/reciters.dart';
import 'package:muslim/features/quran/quran_importer.dart';

void main() {
  final counts = ayahCountsFromMetadataXml(
    File('assets/data/quran-data.xml').readAsStringSync(),
  );
  final alafasy = reciters.firstWhere((e) => e.id == 'ar.alafasy');
  final yasser = reciters.firstWhere((e) => e.id == 'ar.yasseraldossari');
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('audio_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  http.Client okClient(List<Uri> log) => MockClient((req) async {
    log.add(req.url);
    return http.Response.bytes(
      List.filled(100, 7),
      200,
      headers: {'content-length': '100'},
    );
  });

  test('downloads every ayah of a surah and reports progress', () async {
    final log = <Uri>[];
    final d = AudioDownloader(client: okClient(log), root: dir);
    final progress = <int>[];
    await d.downloadSurah(
      alafasy,
      counts,
      112,
      onProgress: (done, total) => progress.add(done),
    );
    expect(log.length, 4); // surah 112 has 4 ayat
    expect(progress.last, 4);
    expect(d.isSurahDownloaded(alafasy, counts, 112), isTrue);
    expect(await d.totalBytes(), 400);
  });

  test('already downloaded files are not fetched again', () async {
    final log = <Uri>[];
    final d = AudioDownloader(client: okClient(log), root: dir);
    await d.downloadSurah(alafasy, counts, 112);
    log.clear();
    await d.downloadSurah(alafasy, counts, 112);
    expect(log, isEmpty);
  });

  test('a failed ayah throws and leaves no partial file', () async {
    var n = 0;
    final client = MockClient((req) async {
      n++;
      if (n == 3) return http.Response('nope', 404);
      return http.Response.bytes(
        List.filled(50, 1),
        200,
        headers: {'content-length': '50'},
      );
    });
    final d = AudioDownloader(client: client, root: dir);
    await expectLater(
      d.downloadSurah(alafasy, counts, 112),
      throwsA(isA<DownloadError>()),
    );
    final leftovers = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.part'));
    expect(leftovers, isEmpty);
    expect(d.isSurahDownloaded(alafasy, counts, 112), isFalse);
  });

  test('a truncated body (length mismatch) is rejected', () async {
    final client = MockClient(
      (req) async => http.Response.bytes(
        List.filled(10, 1),
        200,
        headers: {'content-length': '100'},
      ),
    );
    final d = AudioDownloader(client: client, root: dir);
    await expectLater(
      d.downloadSurah(alafasy, counts, 112),
      throwsA(isA<DownloadError>()),
    );
    expect(d.isSurahDownloaded(alafasy, counts, 112), isFalse);
  });

  test('surah-only reciter downloads one file', () async {
    final log = <Uri>[];
    final d = AudioDownloader(client: okClient(log), root: dir);
    await d.downloadSurah(yasser, counts, 112);
    expect(log.length, 1);
    expect(d.isSurahDownloaded(yasser, counts, 112), isTrue);
  });

  test('deleting a reciter frees its files', () async {
    final d = AudioDownloader(client: okClient([]), root: dir);
    await d.downloadSurah(alafasy, counts, 112);
    await d.deleteReciter(alafasy);
    expect(await d.totalBytes(), 0);
  });
}
