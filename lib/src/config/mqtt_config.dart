import '../../services/config/server_config_service.dart';

class MqttConfig {
  // Dynamic server configuration - now uses ServerConfigService
  static String get serverAddress => ServerConfigService().currentConfig.host;
  static int get port => ServerConfigService().currentConfig.port;
  static const bool useTls = false;
  static const bool useWebSocket = false;

  // Client configuration
  static const int keepAlivePeriod = 60;
  static const bool autoReconnect = true;
  static const bool resubscribeOnAutoReconnect = true;

  // Topic formatting
  static String getStatusTopic(String routeNumber) =>
      'route/$routeNumber/status';
  static String getLocationTopic(String routeNumber) =>
      'route/$routeNumber/location';

  // Client ID generation
  static String generateClientId(String routeNumber, String driverId) {
    return 'driver_${routeNumber}_${driverId}_${DateTime.now().millisecondsSinceEpoch}';
  }

  static String generateBackgroundClientId(
      String routeNumber, String driverId) {
    return 'driver_bg_${routeNumber}_${driverId}_${DateTime.now().millisecondsSinceEpoch}';
  }
}
