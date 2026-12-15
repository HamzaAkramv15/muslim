import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Loads the full IANA set (registry `dart-timezone-package`, `iana-tzdb`).
/// The smaller `latest.dart` set lacks link names such as Europe/Oslo, which
/// devices can report, so it is not used.
void initTimeZones() => tzdata.initializeTimeZones();

class UnknownTimeZone implements Exception {
  UnknownTimeZone(this.name);
  final String name;
  @override
  String toString() => 'UnknownTimeZone: $name';
}

tz.Location locationFor(String ianaName) {
  try {
    return tz.getLocation(ianaName);
  } catch (_) {
    throw UnknownTimeZone(ianaName);
  }
}
