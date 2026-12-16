import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:just_audio/just_audio.dart';

import '../notifications/alert_planner.dart';
import 'reciters.dart';

/// Plays short samples so a user can hear an azan, the five-tick signal or a
/// reciter before choosing it. One sample at a time; [playingKey] says which.
abstract class SoundPreview extends ChangeNotifier {
  String? get playingKey;
  bool get supported;
  Future<void> playAsset(String key, String assetPath);
  Future<void> playUrl(
    String key,
    Uri url, {
    Duration limit = const Duration(seconds: 20),
  });
  Future<void> stop();

  /// Gets the audio engine ready so the first "hear it" tap is instant.
  void warmUp() {}
}

/// Assets (see pubspec `assets/sounds/`) for each alert sound.
const previewAssets = {
  'five_tick': 'assets/sounds/five_tick.wav',
  'azan_1': 'assets/sounds/azan_1_preview.mp3',
  'azan_2': 'assets/sounds/azan_2_preview.mp3',
  'azan_refaat': 'assets/sounds/azan_refaat_preview.mp3',
};

/// Which sample belongs to an alert style (null: nothing to hear).
String? previewKeyFor(AlertStyle s) => switch (s) {
  AlertStyle.fiveTick => 'five_tick',
  AlertStyle.azan => 'azan_1',
  AlertStyle.azan2 => 'azan_2',
  AlertStyle.azanRefaat => 'azan_refaat',
  _ => null,
};

/// The five-vibration signal has no sound on Android, so "hear it" buzzes the
/// phone five times instead (on iPhone it plays the five ticks).
Future<void> playPreviewFor(AlertStyle s) async {
  if (s == AlertStyle.fiveTick &&
      defaultTargetPlatform == TargetPlatform.android) {
    for (var i = 0; i < 5; i++) {
      await HapticFeedback.vibrate();
      await Future<void>.delayed(const Duration(milliseconds: 520));
    }
    return;
  }
  final k = previewKeyFor(s);
  return k == null
      ? soundPreview.stop()
      : soundPreview.playAsset(k, previewAssets[k]!);
}

/// Al-Fatiha is the sample for a reciter (or the first surah they recorded).
Uri reciterSampleUrl(Reciter r) {
  final surah = r.hasSurah(1) ? 1 : (r.surahs!.toList()..sort()).first;
  return surahUrl(r, surah);
}

class JustAudioSoundPreview extends SoundPreview {
  AudioPlayer? _player;
  String? _key;
  Timer? _limit;

  @override
  bool get supported =>
      kIsWeb ||
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.windows,
      }.contains(defaultTargetPlatform);

  @override
  String? get playingKey => _key;

  AudioPlayer _ensure() =>
      _player ??= (AudioPlayer()
        ..processingStateStream.listen((s) {
          if (s == ProcessingState.completed) _finish();
        }));

  void _finish() {
    _limit?.cancel();
    if (_key != null) {
      _key = null;
      notifyListeners();
    }
  }

  Future<void> _start(
    String key,
    Future<void> Function(AudioPlayer p) load,
    Duration? limit,
  ) async {
    if (_key == key) return stop();
    _limit?.cancel();
    _key = key;
    notifyListeners();
    try {
      final p = _ensure();
      await p.stop();
      await load(p);
      if (_key != key) return; // changed while loading
      unawaited(p.play());
      if (limit != null) {
        _limit = Timer(limit, () {
          if (_key == key) stop();
        });
      }
    } catch (_) {
      _finish();
    }
  }

  @override
  Future<void> playAsset(String key, String assetPath) =>
      _start(key, (p) => p.setAsset(assetPath), null);

  @override
  Future<void> playUrl(
    String key,
    Uri url, {
    Duration limit = const Duration(seconds: 20),
  }) => _start(key, (p) => p.setUrl(url.toString()), limit);

  @override
  void warmUp() => _ensure();

  @override
  Future<void> stop() async {
    _limit?.cancel();
    final was = _key;
    _key = null;
    if (was != null) notifyListeners();
    await _player?.stop();
  }

  @override
  void dispose() {
    _limit?.cancel();
    _player?.dispose();
    super.dispose();
  }
}

/// The preview used by the screens. Tests replace it with a fake.
SoundPreview soundPreview = JustAudioSoundPreview();
