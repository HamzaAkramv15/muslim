/// A place the user chose or the device reported. `timeZone` is an IANA name
/// (registry `iana-tzdb`); offsets are never stored, because they change.
class Place {
  const Place({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
  });
  final String name;
  final double latitude;
  final double longitude;
  final String timeZone;
}
