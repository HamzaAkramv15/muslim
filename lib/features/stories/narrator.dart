import 'package:flutter_tts/flutter_tts.dart';

/// Reads a story aloud with the device's own text-to-speech voice. Nothing is
/// recorded or downloaded by the app; which languages can be read, and how
/// well, depends on the voices installed on the device.
abstract class Narrator {
  /// Reads [paragraphs] in order in [language] (a BCP-47 tag such as en-US or
  /// ar). Returns when finished or stopped; false when the device has no voice
  /// for the language.
  Future<bool> speak(List<String> paragraphs, String language);
  Future<void> stop();
}

/// Splits text into pieces a speech engine accepts (Android refuses text over
/// about 4000 characters), cutting at paragraph ends and, for long paragraphs,
/// at sentence ends.
List<String> narrationChunks(List<String> paragraphs, {int max = 1800}) {
  final out = <String>[];
  final cur = StringBuffer();
  void flush() {
    if (cur.isNotEmpty) out.add(cur.toString().trim());
    cur.clear();
  }

  for (final p in paragraphs) {
    final text = p.trim();
    if (text.isEmpty) continue;
    if (text.length > max) {
      flush();
      final parts = text.split(RegExp(r'(?<=[.!?؟۔])\s+'));
      for (final s in parts) {
        if (cur.length + s.length + 1 > max) flush();
        cur.write('$s ');
      }
      flush();
    } else {
      if (cur.length + text.length + 1 > max) flush();
      cur.write('$text\n');
    }
  }
  flush();
  return out;
}

class DeviceNarrator implements Narrator {
  DeviceNarrator([FlutterTts? tts]) : _tts = tts ?? FlutterTts();
  final FlutterTts _tts;
  bool _stopped = false;

  @override
  Future<bool> speak(List<String> paragraphs, String language) async {
    _stopped = false;
    final ok = await _tts.isLanguageAvailable(language);
    if (ok != true && ok != 1) return false;
    await _tts.setLanguage(language);
    await _tts.setSpeechRate(0.45);
    await _tts.awaitSpeakCompletion(true);
    for (final chunk in narrationChunks(paragraphs)) {
      if (_stopped) break;
      await _tts.speak(chunk);
    }
    return true;
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    await _tts.stop();
  }
}
