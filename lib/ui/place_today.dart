import 'package:timezone/timezone.dart' as tz;

import '../app_services.dart';
import '../core/time/timezones.dart';

/// The user's current civil date at their chosen place (device date when no
/// place is set yet). Date part only.
DateTime placeToday(AppServices svc) {
  final place = svc.settings.value.place;
  final nowUtc = svc.now().toUtc();
  if (place == null) {
    final n = svc.now();
    return DateTime(n.year, n.month, n.day);
  }
  final d = tz.TZDateTime.from(nowUtc, locationFor(place.timeZone));
  return DateTime(d.year, d.month, d.day);
}
