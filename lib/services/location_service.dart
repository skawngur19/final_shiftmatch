import 'package:geolocator/geolocator.dart';
import 'package:shiftmatch/utils/geo.dart';

abstract class LocationProvider {
  const LocationProvider();

  Future<GeoPoint?> currentLocation();
}

class DeviceLocationProvider extends LocationProvider {
  const DeviceLocationProvider();

  @override
  Future<GeoPoint?> currentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return null;
      }
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }
      return position == null
          ? null
          : GeoPoint(position.latitude, position.longitude);
    } catch (_) {
      return null; // also covers MissingPluginException in tests
    }
  }
}
