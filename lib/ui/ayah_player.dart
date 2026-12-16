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
  /// recitation allows it: verse-by-verse files and timed surah files).
  Future<void> playFrom({
    required Reciter reciter,
    required Map<int, int> counts,
    required int surah,
    required int ayah,
    AudioDownloader? downloader,
    bool onlyThis = false,
  });
  Future<void> stop();

  /// Gets things ready before the user taps play (creates the player and
  /// loads verse timings) so that playback starts without waiting.
  Future<void> prepare({Reciter? reciter, int? surah, AudioDownloader? downloader}) async {}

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
  int? get currentSurah => _surah;
  @override
  int? get currentAyah => _spans != null
      ? _timedAyah
      : (_currentIndex == null || _firstAyah == null
          ? null
          : _firstAyah! + _currentIndex!);
  int? _currentIndex;

  AudioPlayer _ensurePlayer() {
    var player = _player;
    if (player != null) return player;
    player = _player = AudioPlayer();
    _subs.add(player.currentIndexStream.listen((i) {
      _currentIndex = i;
      notifyListeners();
    }));
    _subs.add(player.positionStream.listen((pos) {
      final spans = _spans;
      if (spans == null) return;
      final ms = pos.inMilliseconds;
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
    }));
    _subs.add(player.playingStream.listen((p) {
      _playing = p;
      if (p) _loading = false;
      notifyListeners();
    }));
    return player;
  }

  TimingStore _timingStore(AudioDownloader? downloader) => _timings ??= TimingStore(
      client: http.Client(),
      cacheDir: downloader == null
          ? null
          : Directory('${downloader.root.path}/timings'));

  @override
  bool canPlayOnlyThis(Reciter reciter) => reciter.followsAyah;

  @override
  Future<void> prepare({Reciter? reciter, int? surah, AudioDownloader? downloader}) async {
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
  }) async {
    _loading = true;
    notifyListeners();
    try {
      await _playFrom(reciter, counts, surah, ayah, downloader, onlyThis);
    } catch (_) {
      _loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _playFrom(Reciter reciter, Map<int, int> counts, int surah, int ayah,
      AudioDownloader? downloader, bool onlyThis) async {
    final player = _ensurePlayer();
    _surah = surah;
    _spans = null;
    _timedAyah = null;
    _stopAtMs = null;
    if (reciter.canHighlightAyah) {
      _firstAyah = ayah;
      final last = onlyThis ? ayah : counts[surah]!;
      final have = downloader?.downloadedAyat(reciter, surah) ?? const <int>{};
      AudioSource src(int a) => have.contains(a)
          ? AudioSource.file(downloader!.fileFor(reciter, surah, a).path)
          : AudioSource.uri(ayahUrl(reciter, counts, surah, a));
      // Start with the first few verses so sound begins at once; the rest of
      // the queue is added while it plays.
      final firstBatchEnd = (ayah + 2) < last ? ayah + 2 : last;
      await player.setAudioSources([for (var a = ayah; a <= firstBatchEnd; a++) src(a)]);
      unawaited(player.play());
      if (firstBatchEnd < last) {
        await player.addAudioSources([for (var a = firstBatchEnd + 1; a <= last; a++) src(a)]);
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
        _source(downloader?.fileFor(reciter, surah), surahUrl(reciter, surah)));
    if (ayah == 1 && !onlyThis) {
      // Nothing to seek to: start the sound now and attach the verse timings
      // (for highlighting) whenever they arrive.
      unawaited(player.play());
      unawaited(timingsFuture.then((s) {
        if (s != null && _surah == surah) {
          _spans = s;
          notifyListeners();
        }
      }, onError: (_) {}));
      return;
    }
    final spans = await timingsFuture.timeout(const Duration(seconds: 2), onTimeout: () => null);
    if (spans != null) {
      _spans = spans;
      final start = ayah > 1 ? startOf(spans, ayah) : null;
      if (start != null) await player.seek(Duration(milliseconds: start));
      if (onlyThis) {
        final end = spans.where((e) => e.ayah == ayah).map((e) => e.endMs).firstOrNull;
        _stopAtMs = end;
      }
    }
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
