import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'five_tick.wav has exactly five separated ticks and is short and soft',
    () {
      final bytes = File('assets/sounds/five_tick.wav').readAsBytesSync();
      final data = ByteData.sublistView(Uint8List.fromList(bytes));
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      final rate = data.getUint32(24, Endian.little);
      final channels = data.getUint16(22, Endian.little);
      final bits = data.getUint16(34, Endian.little);
      expect((channels, bits), (1, 16));
      final n = (bytes.length - 44) ~/ 2;
      final samples = [
        for (var i = 0; i < n; i++) data.getInt16(44 + i * 2, Endian.little),
      ];
      // Envelope in 10 ms windows.
      final w = rate ~/ 100;
      final env = <int>[];
      for (var i = 0; i + w <= n; i += w) {
        var m = 0;
        for (var j = i; j < i + w; j++) {
          m = samples[j].abs() > m ? samples[j].abs() : m;
        }
        env.add(m);
      }
      final peak = env.reduce((a, b) => a > b ? a : b);
      var ticks = 0;
      var inTick = false;
      for (final e in env) {
        final on = e > peak * 0.3;
        if (on && !inTick) ticks++;
        inTick = on;
      }
      expect(ticks, 5);
      expect(n / rate, lessThan(1.5));
      expect(peak, lessThan(32767 * 0.6), reason: 'must not be loud');
    },
  );
}
