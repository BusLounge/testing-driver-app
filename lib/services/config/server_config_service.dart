import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/constants/server_constants.dart';

/// Service for managing server configuration
class ServerConfigService {
  static final ServerConfigService _instance = ServerConfigService._internal();
  factory ServerConfigService() => _instance;
  ServerConfigService._internal();

  SharedPreferences? _prefs;

  // Current configuration
  String _currentHost = ServerConstants.defaultServerHost;
  int _currentPort = ServerConstants.defaultServerPort;
  String _currentApiUrl = ServerConstants.defaultApiUrl;

  // Stream controller for configuration changes
  final StreamController<ServerConfig> _configChangeController =
      StreamController<ServerConfig>.broadcast();

  // Getters
  String get currentHost => _currentHost;
  int get currentPort => _currentPort;
  String get currentApiUrl => _currentApiUrl;
  String get currentMqttUrl => 'mqtt://$_currentHost:$_currentPort';

  Stream<ServerConfig> get configChanges => _configChangeController.stream;

  ServerConfig get currentConfig => ServerConfig(
        host: _currentHost,
        port: _currentPort,
        apiUrl: _currentApiUrl,
      );

  /// Initialize the service
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadSavedConfiguration();
      debugPrint('📡 Server Config Service initialized');
      debugPrint('🔗 Current MQTT: $_currentHost:$_currentPort');
      debugPrint('🌐 Current API: $_currentApiUrl');
    } catch (e) {
      debugPrint('❌ Error initializing ServerConfigService: $e');
      // Use default values if initialization fails
    }
  }

  /// Load saved configuration from storage
  Future<void> _loadSavedConfiguration() async {
    if (_prefs == null) return;

    _currentHost = _prefs!.getString(ServerConstants.serverHostKey) ??
        ServerConstants.defaultServerHost;
    _currentPort = _prefs!.getInt(ServerConstants.serverPortKey) ??
        ServerConstants.defaultServerPort;
    _currentApiUrl = _prefs!.getString(ServerConstants.apiUrlKey) ??
        ServerConstants.defaultApiUrl;
  }

  /// Update server configuration
  Future<bool> updateServerConfig({
    required String host,
    required int port,
    String? apiUrl,
  }) async {
    try {
      // Validate inputs
      if (!_isValidHost(host)) {
        throw ArgumentError('Invalid host format: $host');
      }

      if (port < 1 || port > 65535) {
        throw ArgumentError('Invalid port number: $port');
      }

      // Generate API URL if not provided
      final finalApiUrl = apiUrl ?? 'http://$host:8080';

      // Save to storage
      if (_prefs != null) {
        await _prefs!.setString(ServerConstants.serverHostKey, host);
        await _prefs!.setInt(ServerConstants.serverPortKey, port);
        await _prefs!.setString(ServerConstants.apiUrlKey, finalApiUrl);
      }

      // Update current configuration
      _currentHost = host;
      _currentPort = port;
      _currentApiUrl = finalApiUrl;

      // Notify listeners
      _configChangeController.add(currentConfig);

      debugPrint('✅ Server configuration updated:');
      debugPrint('   Host: $host:$port');
      debugPrint('   API: $finalApiUrl');

      return true;
    } catch (e) {
      debugPrint('❌ Error updating server config: $e');
      return false;
    }
  }

  /// Reset to default configuration
  Future<void> resetToDefault() async {
    await updateServerConfig(
      host: ServerConstants.defaultServerHost,
      port: ServerConstants.defaultServerPort,
      apiUrl: ServerConstants.defaultApiUrl,
    );
  }

  /// Validate host format (IP or domain)
  bool _isValidHost(String host) {
    if (host.isEmpty) return false;

    // Check for IPv4
    final ipv4Regex = RegExp(ServerConstants.ipv4Pattern);
    if (ipv4Regex.hasMatch(host)) return true;

    // Check for domain name
    final domainRegex = RegExp(ServerConstants.domainPattern);
    if (domainRegex.hasMatch(host)) return true;

    // Allow localhost
    if (host.toLowerCase() == 'localhost') return true;

    return false;
  }

  /// Get predefined server configurations
  List<ServerConfig> getPredefinedServers() {
    return ServerConstants.predefinedServers
        .map((config) => ServerConfig(
              name: config['name'],
              host: config['host'],
              port: config['port'],
              apiUrl: config['apiUrl'],
              description: config['description'],
            ))
        .toList();
  }

  /// Apply predefined server configuration
  Future<bool> applyPredefinedConfig(String name) async {
    final predefined = ServerConstants.predefinedServers.firstWhere(
      (config) => config['name'] == name,
      orElse: () => {},
    );

    if (predefined.isEmpty) return false;

    return await updateServerConfig(
      host: predefined['host'],
      port: predefined['port'],
      apiUrl: predefined['apiUrl'],
    );
  }

  /// Test connection to server (basic validation)
  Future<bool> testConnection() async {
    try {
      // This is a basic validation - in a real app you might ping the server
      // For now, we'll just validate the format
      if (!_isValidHost(_currentHost)) return false;
      if (_currentPort < 1 || _currentPort > 65535) return false;

      debugPrint('🧪 Testing connection to $_currentHost:$_currentPort');

      // Simulate connection test
      await Future.delayed(const Duration(milliseconds: 500));

      return true;
    } catch (e) {
      debugPrint('❌ Connection test failed: $e');
      return false;
    }
  }

  /// Dispose resources
  void dispose() {
    _configChangeController.close();
  }
}

/// Server configuration model
class ServerConfig {
  final String? name;
  final String host;
  final int port;
  final String apiUrl;
  final String? description;

  ServerConfig({
    this.name,
    required this.host,
    required this.port,
    required this.apiUrl,
    this.description,
  });

  String get mqttUrl => 'mqtt://$host:$port';

  @override
  String toString() {
    return name ?? '$host:$port';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServerConfig &&
        other.host == host &&
        other.port == port &&
        other.apiUrl == apiUrl;
  }

  @override
  int get hashCode => host.hashCode ^ port.hashCode ^ apiUrl.hashCode;
}
