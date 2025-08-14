class LocationData {
  final double latitude;
  final double longitude;
  final double? accuracy;
  final double? heading;
  final double? speed;
  final double? altitude;
  final DateTime timestamp;

  LocationData({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.heading,
    this.speed,
    this.altitude,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      latitude: map['latitude'],
      longitude: map['longitude'],
      accuracy: map['accuracy'],
      heading: map['heading'],
      speed: map['speed'],
      altitude: map['altitude'],
      timestamp: map['timestamp'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(map['timestamp']) 
        : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'heading': heading,
      'speed': speed,
      'altitude': altitude,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}