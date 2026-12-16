import 'dart:async';
import 'dart:io' show Directory;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'package:http/http.dart' as http;

import '../features/audio/ayah_timings.dart';
import '../features/audio/downloader.dart';
import '../features/audio/reciters.dart';

/// Audio controller used by the reader. One player for the whole app section.
/// Verse-by-verse reciters play ayah files in order and expose the current
/// ayah for highlighting; surah-only reciters play one file and expose no ayah.
abstract class AyahPlayer extends ChangeNotifier {
  bool get supported;
  bool get playing;

  /// True from the tap until sound starts, so the screen can show it is working.
  bool get loading => false;
  int? get currentSurah;
  int? get currentAyah;

  /// Plays from [ayah]. With [onlyThis] it stops after that one verse (when the
  /// recitation allows it: verse-by-verse files and timed surah files). With
  /// [endSurah]/[endAyah] it stops after that verse, which can be in a later
  /// surah (for "to the end of the juz"). With neither it plays to the end of
  /// the surah.
  Future<void> playFrom({
    required Reciter reciter,
    required Map<int, int> counts,
    required int surah,
    required int ayah,
    AudioDownloader? downloader,
    bool onlyThis = false,
    int? endSurah,
    int? endAyah,
  });
  Future<void> stop();

  /// Gets things ready before the user taps play (creates the player and
  /// loads verse timings) so that playback starts without waiting.
  Future<void> prepare({
    Reciter? reciter,
    int? surah,
    AudioDownloader? downloader,
  }) async {}

  /// True when [reciter] can stop after one verse.
  bool canPlayOnlyThis(Reciter reciter) => reciter.followsAyah;
}

AyahPlayer createAyahPlayer() => JustAudioAyahPlayer();

/// just_audio supports Android, iOS, macOS and web (registry
/// `just-audio-package`); Linux and Windows need extra packages not added yet.
class JustAudioAyahPlayer extends AyahPlayer {
  AudioPlayer? _player;
  final _subs = <StreamSubscription<Object?>>[];
  int? _surah;
  int? _firstAyah;
  bool _playing = false;
  bool _loading = false;
  List<(int, int)>?
  _queue; // (surah, ayah) of every queued verse when a play crosses surahs
  (int, int)?
  _juzStop; // (source index, ms) where a multi-surah play of timed files stops
  int?
  _spansIndex; // the source the verse timings belong to (null: the only one)
  List<AyahSpan>? _spans; // timings of the surah file being played
  int? _stopAtMs; // for "only this verse" on timed surah files
  int? _timedAyah;
  TimingStore? _timings;

  @override
  bool get supported =>
      kIsWeb ||
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);

  @override
  bool get playing => _playing;
  @override
  bool get loading => _loading;
  @override
  int? get currentSurah {
    final q = _queue, i = _currentIndex;
    if (q != null && i != null && i < q.length) return q[i].$1;
    return _surah;
  }

  @override
  int? get currentAyah => _queue != null
      ? (_currentIndex != null && _currentIndex! < _queue!.length
            ? _queue![_currentIndex!].$2
            : null)
      : _spans != null
      ? _timedAyah
      : (_currentIndex == null || _firstAyah == null
            ? null
            : _firstAyah! + _currentIndex!);
  int? _currentIndex;

  AudioPlayer _ensurePlayer() {
    var player = _player;
    if (player != null) return player;
    player = _player = AudioPlayer();
    _subs.add(
      player.currentIndexStream.listen((i) {
        _currentIndex = i;
        notifyListeners();
      }),
    );
    _subs.add(
      player.positionStream.listen((pos) {
        final ms = pos.inMilliseconds;
        final js = _juzStop;
        if (js != null && _currentIndex == js.$1 && ms >= js.$2) {
          _juzStop = null;
          _player?.pause();
          return;
        }
        final spans = _spans;
        if (spans == null) return;
        if (_spansIndex != null && _currentIndex != _spansIndex) return;
        final stopAt = _stopAtMs;
        if (stopAt != null && ms >= stopAt) {
          _stopAtMs = null;
          _player?.pause();
          return;
        }
        final a = ayahAt(spans, ms);
        if (a != _timedAyah) {
          _timedAyah = a;
          notifyListeners();
        }
      }),
    );
    _subs.add(
      player.playingStream.listen((p) {
        _playing = p;
        if (p) _loading = false;
        notifyListeners();
      }),
    );
    return player;
  }

  TimingStore _timingStore(AudioDownloader? downloader) =>
      _timings ??= TimingStore(
        client: http.Client(),
        cacheDir: downloader == null
            ? null
            : Directory('${downloader.root.path}/timings'),
      );

  @override
  bool canPlayOnlyThis(Reciter reciter) => reciter.followsAyah;

  @override
  Future<void> prepare({
    Reciter? reciter,
    int? surah,
    AudioDownloader? downloader,
  }) async {
    _ensurePlayer();
    final id = reciter?.timingId;
    if (id != null && surah != null && !kIsWeb) {
      // Warm the timings cache now; playback will find them ready.
      unawaited(_timingStore(downloader).load(id, surah));
    }
  }

  @override
  Future<void> playFrom({
    required Reciter reciter,
    required Map<int, int> counts,
    required int surah,
    required int ayah,
    AudioDownloader? downloader,
    bool onlyThis = false,
    int? endSurah,
    int? endAyah,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      await _playFrom(
        reciter,
        counts,
        surah,
        ayah,
        downloader,
        onlyThis,
        endSurah,
        endAyah,
      );
    } catch (_) {
      _loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _playFrom(
    Reciter reciter,
    Map<int, int> counts,
    int surah,
    int ayah,
    AudioDownloader? downloader,
    bool onlyThis,
    int? endSurah,
    int? endAyah,
  ) async {
    final player = _ensurePlayer();
    _queue = null;
    _juzStop = null;
    _spansIndex = null;
    if (endSurah != null && endAyah != null && endSurah > surah) {
      return _playAcross(
        player,
        reciter,
        counts,
        surah,
        ayah,
        endSurah,
        endAyah,
        downloader,
      );
    }
    // A stop inside the same surah is the same as "only this verse", but later.
    final stopAyah = onlyThis ? ayah : (endSurah == surah ? endAyah : null);
    _surah = surah;
    _spans = null;
    _timedAyah = null;
    _stopAtMs = null;
    if (reciter.canHighlightAyah) {
      _firstAyah = ayah;
      final last = stopAyah ?? counts[surah]!;
      final have = downloader?.downloadedAyat(reciter, surah) ?? const <int>{};
      AudioSource src(int a) => have.contains(a)
          ? AudioSource.file(downloader!.fileFor(reciter, surah, a).path)
          : AudioSource.uri(ayahUrl(reciter, counts, surah, a));
      // Start with the first few verses so sound begins at once; the rest of
      // the queue is added while it plays.
      final firstBatchEnd = (ayah + 2) < last ? ayah + 2 : last;
      await player.setAudioSources([
        for (var a = ayah; a <= firstBatchEnd; a++) src(a),
      ]);
      unawaited(player.play());
      if (firstBatchEnd < last) {
        await player.addAudioSources([
          for (var a = firstBatchEnd + 1; a <= last; a++) src(a),
        ]);
      }
      return;
    }
    _firstAyah = null;
    final readId = reciter.timingId;
    // Load the timings while the file buffers, instead of one after the other.
    final timingsFuture = (readId != null && !kIsWeb)
        ? _timingStore(downloader).load(readId, surah)
        : Future<List<AyahSpan>?>.value(null);
    await player.setAudioSource(
      _source(downloader?.fileFor(reciter, surah), surahUrl(reciter, surah)),
    );
    if (ayah == 1 && stopAyah == null) {
      // Nothing to seek to: start the sound now and attach the verse timings
      // (for highlighting) whenever they arrive.
      unawaited(player.play());
      unawaited(
        timingsFuture.then((s) {
          if (s != null && _surah == surah) {
            _spans = s;
            notifyListeners();
          }
        }, onError: (_) {}),
      );
      return;
    }
    final spans = await timingsFuture.timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
    if (spans != null) {
      _spans = spans;
      final start = ayah > 1 ? startOf(spans, ayah) : null;
      if (start != null) await player.seek(Duration(milliseconds: start));
      if (stopAyah != null) {
        final end = spans
            .where((e) => e.ayah == stopAyah)
            .map((e) => e.endMs)
            .firstOrNull;
        _stopAtMs = end;
      }
    }
    unawaited(player.play());
  }

  /// Plays from [surah]:[ayah] through [endSurah]:[endAyah], across surahs.
  Future<void> _playAcross(
    AudioPlayer player,
    Reciter reciter,
    Map<int, int> counts,
    int surah,
    int ayah,
    int endSurah,
    int endAyah,
    AudioDownloader? downloader,
  ) async {
    _surah = surah;
    _spans = null;
    _timedAyah = null;
    _stopAtMs = null;
    if (reciter.canHighlightAyah) {
      _firstAyah = ayah;
      final list = <(int, int)>[];
      for (var s = surah; s <= endSurah; s++) {
        final from = s == surah ? ayah : 1;
        final to = s == endSurah ? endAyah : counts[s]!;
        for (var a = from; a <= to; a++) {
          list.add((s, a));
        }
      }
      _queue = list;
      final haves = <int, Set<int>>{};
      AudioSource src((int, int) v) {
        final have = haves[v.$1] ??=
            downloader?.downloadedAyat(reciter, v.$1) ?? const <int>{};
        return have.contains(v.$2)
            ? AudioSource.file(downloader!.fileFor(reciter, v.$1, v.$2).path)
            : AudioSource.uri(ayahUrl(reciter, counts, v.$1, v.$2));
      }

      final firstEnd = list.length < 3 ? list.length : 3;
      await player.setAudioSources([
        for (final v in list.take(firstEnd)) src(v),
      ]);
      unawaited(player.play());
      if (firstEnd < list.length) {
        await player.addAudioSources([
          for (final v in list.skip(firstEnd)) src(v),
        ]);
      }
      return;
    }
    // Whole-surah files: one file per surah, stopping at the end verse of the last.
    _firstAyah = null;
    var last = endSurah;
    for (var s = surah; s <= endSurah; s++) {
      if (!reciter.hasSurah(s)) {
        last = s - 1;
        break;
      }
    }
    if (last < surah) last = surah;
    final id = reciter.timingId;
    final firstTimings = (id != null && !kIsWeb)
        ? _timingStore(downloader).load(id, surah)
        : Future<List<AyahSpan>?>.value(null);
    final lastTimings = (id != null && !kIsWeb && last == endSurah)
        ? _timingStore(downloader).load(id, endSurah)
        : Future<List<AyahSpan>?>.value(null);
    await player.setAudioSources([
      for (var s = surah; s <= last; s++)
        _source(downloader?.fileFor(reciter, s), surahUrl(reciter, s)),
    ]);
    final spans = await firstTimings.timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
    if (spans != null) {
      _spans = spans;
      _spansIndex = 0;
      final start = ayah > 1 ? startOf(spans, ayah) : null;
      if (start != null)
        await player.seek(Duration(milliseconds: start), index: 0);
    }
    final endSpans = await lastTimings.timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
    final endMs = endSpans
        ?.where((e) => e.ayah == endAyah)
        .map((e) => e.endMs)
        .firstOrNull;
    if (endMs != null) _juzStop = (last - surah, endMs);
    unawaited(player.play());
  }

  AudioSource _source(dynamic file, Uri url) {
    if (file != null && !kIsWeb && file.existsSync()) {
      return AudioSource.file(file.path);
    }
    return AudioSource.uri(url);
  }

  @override
  Future<void> stop() async {
    await _player?.stop();
    _playing = false;
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player?.dispose();
    super.dispose();
  }
}
