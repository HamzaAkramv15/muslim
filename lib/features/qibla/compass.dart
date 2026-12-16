import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';

/// Magnetic heading in degrees clockwise from magnetic north, or null stream
/// when no sensor exists. Declination is NOT applied (see warning text).
abstract class CompassSource {
  Stream<double?>? get headings;
}

class DeviceCompass implements CompassSource {
  @override
  Stream<double?>? get headings {
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!mobile) return null;
    return FlutterCompass.events?.map((e) => e.heading);
  }
}
