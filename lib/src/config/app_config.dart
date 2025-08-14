class AppConfig {
  // App information
  static const String appName = "Route Bus Driver Tracker";
  static const String appVersion = "1.0.0";
  
  // Background service configuration
  static const int locationUpdateIntervalMs = 5000;  // 5 seconds
  static const int locationDistanceFilterMeters = 3; // 3 meters
  
  // Location accuracy settings
  static const String locationAccuracy = "high";
  
  // Background service notification configuration
  static const int notificationId = 888;
}