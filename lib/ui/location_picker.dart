import 'package:shared_preferences/shared_preferences.dart';

import '../features/notifications/alert_planner.dart';
import '../features/prayer/schedule_service.dart';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../features/location/place.dart';
import '../features/prayer/method_recommendation.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// Provides the device position on request only (no continuous tracking).
abstract class DeviceLocation {
  /// Returns null when permission is denied or location is unavailable.
  Future<Place?> current();
}

class GeolocatorLocation implements DeviceLocation {
  @override
  Future<Place?> current() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      return Place(
        name: 'GPS',
        latitude: pos.latitude,
        longitude: pos.longitude,
        timeZone: tzInfo.identifier,
      );
    } catch (e) {
      debugPrint('location failed: $e');
      return null;
    }
  }
}

Future<void> pickLocation(
  BuildContext context,
  AppServices services, {
  DeviceLocation? device,
}) async {
  final place = await Navigator.of(context).push<Place>(
    MaterialPageRoute(
      builder: (_) => LocationPickerScreen(
        services: services,
        device: device ?? GeolocatorLocation(),
      ),
    ),
  );
  if (place != null) {
    // The calculation method follows the place automatically; the user is
    // told which one was used and can change it in Settings.
    final method = recommendMethodFor(place, services.cities);
    await services.settings.update(
      services.settings.value.copyWith(place: place, methodId: method),
    );
    if (method != null && context.mounted) {
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(l.methodAuto(methodName(l, method)))),
      );
    }
    if (context.mounted) await _offerFirstAlerts(context, services);
  }
}

/// First time a place is set: offer prayer alerts, telling the user plainly
/// what the default sounds like (five short ticks) and where to change it.
Future<void> _offerFirstAlerts(
  BuildContext context,
  AppServices services,
) async {
  if (services.settings.value.alerts.isNotEmpty) return;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('alerts.offered') == true || !context.mounted) return;
  await prefs.setBool('alerts.offered', true);
  if (!context.mounted) return;
  final l = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.alertsOfferTitle),
      content: Text(l.alertsOfferBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.alertsOfferLater),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.alertsOfferYes),
        ),
      ],
    ),
  );
  if (yes != true) return;
  const fiveTick = AlertSetting(enabled: true, style: AlertStyle.fiveTick);
  await services.settings.update(
    services.settings.value.copyWith(
      alerts: {
        for (final p in const [
          Prayer.fajr,
          Prayer.dhuhr,
          Prayer.asr,
          Prayer.maghrib,
          Prayer.isha,
        ])
          p: fiveTick,
      },
    ),
  );
  final r = await services.syncAlerts(requestPermission: true);
  if (context.mounted) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            r.permissionDenied ? l.alertsPermissionDenied : l.alertsOfferDone,
          ),
        ),
      );
  }
}

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({
    super.key,
    required this.services,
    required this.device,
  });
  final AppServices services;
  final DeviceLocation device;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _controller = TextEditingController();
  String _query = '';
  bool _denied = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final results = widget.services.cities.search(_query);
    return Scaffold(
      appBar: AppBar(title: Text(l.locationLabel)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: l.searchCity,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.my_location),
            title: Text(l.useMyLocation),
            onTap: () async {
              final p = await widget.device.current();
              if (!context.mounted) return;
              if (p == null) {
                setState(() => _denied = true);
              } else {
                final near = widget.services.cities.nearest(
                  p.latitude,
                  p.longitude,
                  withinKm: 50,
                );
                Navigator.of(context).pop(
                  Place(
                    name: near?.place.name ?? p.name,
                    latitude: p.latitude,
                    longitude: p.longitude,
                    timeZone: p.timeZone,
                  ),
                );
              }
            },
          ),
          if (_denied)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l.locationDenied,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: _query.trim().isNotEmpty && results.isEmpty
                ? Center(child: Text(l.noResults))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final c = results[i];
                      return ListTile(
                        title: Text(c.place.name),
                        subtitle: Text('${c.country} · ${c.place.timeZone}'),
                        onTap: () => Navigator.of(context).pop(c.place),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
