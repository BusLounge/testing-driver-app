/// Server configuration constants for the driver app
class ServerConstants {
  // Default server configuration
  static const String defaultServerHost = '15.206.195.178';
  static const int defaultServerPort = 1883;
  static const String defaultApiUrl = 'http://15.206.195.178:8080';

  // Environment-based server URL
  static const String serverHost = String.fromEnvironment(
    'MQTT_SERVER_HOST',
    defaultValue: defaultServerHost,
  );

  static const int serverPort = int.fromEnvironment(
    'MQTT_SERVER_PORT',
    defaultValue: defaultServerPort,
  );

  static const String apiUrl = String.fromEnvironment(
    'API_SERVER_URL',
    defaultValue: defaultApiUrl,
  );

  // Connection configuration
  static const int keepAlivePeriod = 60;
  static const bool autoReconnect = true;
  static const bool resubscribeOnAutoReconnect = true;
  static const bool useTls = false;
  static const bool useWebSocket = false;

  // Storage keys for persistence
  static const String serverHostKey = 'mqtt_server_host';
  static const String serverPortKey = 'mqtt_server_port';
  static const String apiUrlKey = 'api_server_url';
  static const String lastUsedConfigKey = 'last_used_server_config';

  // Validation patterns
  static const String ipv4Pattern =
      r'^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$';
  static const String domainPattern =
      r'^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*$';

  // Predefined server configurations
  static const List<Map<String, dynamic>> predefinedServers = [
    {
      'name': 'Production Server',
      'host': '15.206.195.178',
      'port': 1883,
      'apiUrl': 'http://15.206.195.178:8080',
      'description': 'Live production server',
    },
    {
      'name': 'Local Development',
      'host': 'localhost',
      'port': 1883,
      'apiUrl': 'http://localhost:8080',
      'description': 'Local development server',
    },
    {
      'name': 'Test Server',
      'host': '192.168.1.100',
      'port': 1883,
      'apiUrl': 'http://192.168.1.100:8080',
      'description': 'Internal test server',
    },
  ];
}
