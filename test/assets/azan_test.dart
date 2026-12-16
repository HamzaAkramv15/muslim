import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Azan sound files exist for every platform and respect the iOS limit', () {
    final android = File('android/app/src/main/res/raw/azan_default.mp3');
    final ios = File('ios/Runner/azan_default.wav');
    final mac = File('macos/Runner/azan_default.wav');
    expect(android.existsSync(), isTrue);
    expect(ios.existsSync(), isTrue);
    expect(mac.existsSync(), isTrue);
    // 22.05 kHz mono 16-bit PCM: 44100 bytes per second plus a 44 byte header.
    // iOS ignores notification sounds longer than 30 seconds.
    final seconds = (ios.lengthSync() - 44) / 44100;
    expect(seconds, lessThanOrEqualTo(30));
    expect(seconds, greaterThan(20));
    expect(mac.lengthSync(), ios.lengthSync());
  });

  test('keep.xml protects the Azan resource from shrinking', () {
    final keep = File('android/app/src/main/res/raw/keep.xml')
        .readAsStringSync();
    expect(keep, contains('@raw/azan_default'));
  });
}
