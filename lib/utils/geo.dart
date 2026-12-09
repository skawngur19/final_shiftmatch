import 'dart:math' as math;

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

double _toRadians(double degrees) => degrees * (math.pi / 180.0);

double distanceKmBetween(GeoPoint a, GeoPoint b) {
  const earthRadiusKm = 6371.0;
  final dLat = _toRadians(b.latitude - a.latitude);
  final dLon = _toRadians(b.longitude - a.longitude);
  final lat1 = _toRadians(a.latitude);
  final lat2 = _toRadians(b.latitude);

  final sinHalfLat = math.sin(dLat / 2);
  final sinHalfLon = math.sin(dLon / 2);
  final h = sinHalfLat * sinHalfLat +
      math.cos(lat1) * math.cos(lat2) * sinHalfLon * sinHalfLon;

  return 2 * earthRadiusKm * math.asin(math.min(1.0, math.sqrt(h)));
}

String formatDistanceKm(double km) =>
    km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.toStringAsFixed(0)} km';
