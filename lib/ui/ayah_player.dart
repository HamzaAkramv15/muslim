import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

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
  int? get currentAyah => _currentIndex == null || _firstAyah == null
      ? null
      : _firstAyah! + _currentIndex!;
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
      _subs.add(player.playingStream.listen((p) {
        _playing = p;
        notifyListeners();
      }));
    }
    _surah = surah;
    if (reciter.canHighlightAyah) {
      _firstAyah = ayah;
      final sources = <AudioSource>[
        for (var a = ayah; a <= counts[surah]!; a++)
          _source(downloader?.fileFor(reciter, surah, a),
              ayahUrl(reciter, counts, surah, a))
      ];
      await player.setAudioSources(sources);
    } else {
      _firstAyah = null;
      await player.setAudioSource(_source(
          downloader?.fileFor(reciter, surah), surahUrl(reciter, surah)));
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
