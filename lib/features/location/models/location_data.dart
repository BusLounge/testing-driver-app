/// Model representing location data with additional driver context
class LocationData {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double? speed;
  final double? heading;
  final double? accuracy;
  final String driverId;
  final String driverName;
  final String routeNumber;

  LocationData({
    required this.latitude,
    required this.longitude,
    DateTime? timestamp,
    this.speed,
    this.heading,
    this.accuracy,
    required this.driverId,
    required this.driverName,
    required this.routeNumber,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Convert to a map for MQTT publishing
  Map<String, dynamic> toMap() {
    return {
      'lat': latitude,
      'lng': longitude,
      'timestamp': timestamp.toIso8601String(),
      'speed': speed != null ? speed! * 3.6 : 0.0, // Convert m/s to km/h
      'heading': heading ?? 0.0,
      'accuracy': accuracy ?? 0.0,
      'driverId': driverId,
      'driverName': driverName,
      'routeNo': routeNumber,
      'messageType': 'location',
    };
  }

  /// Create a LocationData object from a location package data
  static LocationData fromLocationData({
    required dynamic locationData,
    required String driverId,
    required String driverName,
    required String routeNumber,
  }) {
    return LocationData(
      latitude: locationData.latitude,
      longitude: locationData.longitude,
      speed: locationData.speed,
      heading: locationData.heading,
      accuracy: locationData.accuracy,
      driverId: driverId,
      driverName: driverName,
      routeNumber: routeNumber,
    );
  }

  /// Format coordinates as a string
  String formatCoordinates() {
    return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  }

  /// Format speed as a string with km/h
  String formatSpeed() {
    final speedKmh = (speed ?? 0) * 3.6;
    return '${speedKmh.toStringAsFixed(1)} km/h';
  }

  /// Format accuracy as a string with meters
  String formatAccuracy() {
    return '${(accuracy ?? 0).toStringAsFixed(1)} m';
  }

  /// Format heading as a string with degrees
  String formatHeading() {
    return '${(heading ?? 0).toStringAsFixed(1)}°';
  }
}