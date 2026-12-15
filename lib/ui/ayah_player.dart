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
  int? get currentSurah;
  int? get currentAyah;
  Future<void> playFrom({
    required Reciter reciter,
    required Map<int, int> counts,
    required int surah,
    required int ayah,
    AudioDownloader? downloader,
  });
  Future<void> stop();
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
  List<AyahSpan>? _spans; // timings of the surah file being played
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
  int? get currentSurah => _surah;
  @override
  int? get currentAyah => _spans != null
      ? _timedAyah
      : (_currentIndex == null || _firstAyah == null
          ? null
          : _firstAyah! + _currentIndex!);
  int? _currentIndex;

  @override
  Future<void> playFrom({
    required Reciter reciter,
    required Map<int, int> counts,
    required int surah,
    required int ayah,
    AudioDownloader? downloader,
  }) async {
    var player = _player;
    if (player == null) {
      player = _player = AudioPlayer();
      _subs.add(player.currentIndexStream.listen((i) {
        _currentIndex = i;
        notifyListeners();
      }));
      _subs.add(player.positionStream.listen((pos) {
        final spans = _spans;
        if (spans == null) return;
        final a = ayahAt(spans, pos.inMilliseconds);
        if (a != _timedAyah) {
          _timedAyah = a;
          notifyListeners();
        }
      }));
      _subs.add(player.playingStream.listen((p) {
        _playing = p;
        notifyListeners();
      }));
    }
    _surah = surah;
    _spans = null;
    _timedAyah = null;
    if (reciter.canHighlightAyah) {
      _firstAyah = ayah;
      final have = downloader?.downloadedAyat(reciter, surah) ?? const <int>{};
      final sources = <AudioSource>[
        for (var a = ayah; a <= counts[surah]!; a++)
          have.contains(a)
              ? AudioSource.file(downloader!.fileFor(reciter, surah, a).path)
              : AudioSource.uri(ayahUrl(reciter, counts, surah, a))
      ];
      await player.setAudioSources(sources);
    } else {
      _firstAyah = null;
      await player.setAudioSource(_source(
          downloader?.fileFor(reciter, surah), surahUrl(reciter, surah)));
      final readId = reciter.timingId;
      if (readId != null && !kIsWeb) {
        _timings ??= TimingStore(
            client: http.Client(),
            cacheDir: downloader == null
                ? null
                : Directory('${downloader.root.path}/timings'));
        final spans = await _timings!.load(readId, surah);
        if (spans != null) {
          _spans = spans;
          final start = ayah > 1 ? startOf(spans, ayah) : null;
          if (start != null) await player.seek(Duration(milliseconds: start));
        }
      }
    }
    await player.play();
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
