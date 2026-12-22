import 'dart:math';

class RoutePoint {
  const RoutePoint({
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.accuracy,
    this.altitude,
    this.speed,
  });

  static const _earthRadiusInMeters = 6371000.0;
  static const _maxAccuracyInMeters = 25.0;

  final double latitude;
  final double longitude;
  final DateTime recordedAt;

  // Raio de erro, em metros. Nulo quando o aparelho não informa.
  final double? accuracy;
  final double? altitude;

  // Metros por segundo.
  final double? speed;

  bool get isPrecise => (accuracy ?? 0) <= _maxAccuracyInMeters;

  double distanceInMetersTo(RoutePoint other) {
    final latitudeDelta = _radians(other.latitude - latitude);
    final longitudeDelta = _radians(other.longitude - longitude);
    final a =
        pow(sin(latitudeDelta / 2), 2) +
        pow(sin(longitudeDelta / 2), 2) *
            cos(_radians(latitude)) *
            cos(_radians(other.latitude));

    return 2 * _earthRadiusInMeters * asin(min(1, sqrt(a)));
  }

  static double _radians(double degrees) => degrees * pi / 180;
}
