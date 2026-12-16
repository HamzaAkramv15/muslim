import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// When one ayah is being recited inside a surah file, in milliseconds.
class AyahSpan {
  const AyahSpan(this.ayah, this.startMs, this.endMs);
  final int ayah, startMs, endMs;
}

/// Parses the mp3quran.net `ayat_timing` response. Entry 0 is the lead-in
/// before the first ayah and is kept out of the list so it is never shown as
/// an ayah.
List<AyahSpan> parseTimings(String json) {
  final raw = jsonDecode(json);
  if (raw is! List) return const [];
  final out = <AyahSpan>[];
  for (final e in raw) {
    if (e is! Map) continue;
    final a = e['ayah'], s = e['start_time'], t = e['end_time'];
    if (a is! int || s is! int || t is! int || a < 1 || t < s) continue;
    out.add(AyahSpan(a, s, t));
  }
  out.sort((x, y) => x.startMs.compareTo(y.startMs));
  return out;
}

/// The ayah being recited at [ms], or null during the lead-in or after the
/// last ayah. Binary search over spans sorted by start time.
int? ayahAt(List<AyahSpan> spans, int ms) {
  var lo = 0, hi = spans.length - 1;
  while (lo <= hi) {
    final mid = (lo + hi) >> 1;
    final s = spans[mid];
    if (ms < s.startMs) {
      hi = mid - 1;
    } else if (ms >= s.endMs) {
      lo = mid + 1;
    } else {
      return s.ayah;
    }
  }
  return null;
}

int? startOf(List<AyahSpan> spans, int ayah) {
  for (final s in spans) {
    if (s.ayah == ayah) return s.startMs;
  }
  return null;
}

/// Loads timings for one surah of one recitation: from the device cache if
/// present, otherwise from the API (and then cached). Null when unavailable,
/// in which case playback simply has no highlight.
class TimingStore {
  TimingStore({required this.client, this.cacheDir});
  final http.Client client;
  final Directory? cacheDir;
  final _memory = <String, List<AyahSpan>>{};

  Future<List<AyahSpan>?> load(int readId, int surah) async {
    final key = '$readId-$surah';
    final hit = _memory[key];
    if (hit != null) return hit;
    final file = cacheDir == null
        ? null
        : File(p.join(cacheDir!.path, '$key.json'));
    try {
      if (file != null && file.existsSync()) {
        final spans = parseTimings(file.readAsStringSync());
        if (spans.isNotEmpty) return _memory[key] = spans;
      }
      final res = await client
          .get(
            Uri.parse(
              'https://mp3quran.net/api/v3/ayat_timing?surah=$surah&read=$readId',
            ),
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      final spans = parseTimings(res.body);
      if (spans.isEmpty) return null;
      if (file != null) {
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(res.body);
      }
      return _memory[key] = spans;
    } catch (_) {
      return null;
    }
  }
}
