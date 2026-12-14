import 'package:geolocator/geolocator.dart';

/// The phone's position, for the node's SOS.
class LocationService {
  /// Current position, or the last known one if a fresh fix takes too
  /// long. With [ask] the user is asked for permission when needed;
  /// without it the position is only read if permission was given before.
  static Future<Position?> current({bool ask = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && ask) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (_) {
        return await Geolocator.getLastKnownPosition();
      }
    } catch (_) {
      return null;
    }
  }
}
