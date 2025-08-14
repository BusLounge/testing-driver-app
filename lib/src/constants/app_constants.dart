class AppConstants {
  // Notification channel
  static const String notificationChannelId = 'driver_location_service';
  static const String notificationChannelName = 'Driver Location Service';
  static const String notificationChannelDescription = 
      'This channel is used for location sharing notifications.';
  
  // Background service messages
  static const String startTrackingCommand = 'start_tracking';
  static const String stopTrackingCommand = 'stop_tracking';
  static const String updateStatusCommand = 'update_status';
  
  // Status messages
  static const String statusOnline = 'online';
  static const String statusOffline = 'offline';
  static const String statusActive = 'active';
  
  // Message types
  static const String messageTypeStatus = 'status';
  static const String messageTypeLocation = 'location';
  
  // Default status message
  static const String defaultStatusMessage = 
      "Select route and enter details to start tracking";
}