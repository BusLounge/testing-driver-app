import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:location/location.dart' as loc;
import 'mqtt_client_manager.dart';
import '../../src/constants/app_constants.dart';
import '../config/server_config_service.dart';

/// Service responsible for MQTT communication
class MqttService {
  // Main client
  MqttServerClient? _mqttClient;
  bool _isConnected = false;

  // Background client
  static MqttServerClient? _backgroundMqttClient;

  // Configuration monitoring
  final ServerConfigService _configService = ServerConfigService();
  StreamSubscription<ServerConfig>? _configSubscription;

  // Driver information
  String _routeNumber = '';
  String _driverId = '';
  String _driverName = '';

  // Callbacks
  Function? _onConnected;
  Function? _onDisconnected;
  Function? _onReconnecting;

  // Public getters
  bool get isConnected => _isConnected;
  String get routeNumber => _routeNumber;
  String get driverId => _driverId;
  String get driverName => _driverName;
  ServerConfig get currentServerConfig => _configService.currentConfig;

  // Singleton instance
  static final MqttService _instance = MqttService._internal();

  factory MqttService() {
    return _instance;
  }

  MqttService._internal() {
    // Listen for server configuration changes
    _configSubscription =
        _configService.configChanges.listen(_onServerConfigChanged);
  }

  /// Handle server configuration changes
  void _onServerConfigChanged(ServerConfig newConfig) {
    debugPrint(
        '🔧 Server configuration changed to ${newConfig.host}:${newConfig.port}');

    if (_isConnected) {
      debugPrint('🔄 Reconnecting due to server config change...');
      disconnect();
      // Reconnect with new configuration after a brief delay
      Future.delayed(const Duration(seconds: 1), () {
        connect();
      });
    }
  }

  /// Dispose of resources
  void dispose() {
    _configSubscription?.cancel();
    disconnect();
  }

  // Set up driver information and connection details
  void initialize({
    required String routeNumber,
    required String driverId,
    required String driverName,
    Function? onConnected,
    Function? onDisconnected,
    Function? onReconnecting,
  }) {
    _routeNumber = routeNumber;
    _driverId = driverId;
    _driverName = driverName;
    _onConnected = onConnected;
    _onDisconnected = onDisconnected;
    _onReconnecting = onReconnecting;
  }

  // Connect to MQTT broker
  Future<bool> connect() async {
    if (_routeNumber.isEmpty || _driverId.isEmpty) {
      debugPrint('❌ Cannot connect - route or driver ID not set');
      return false;
    }

    try {
      // Create and configure client
      _mqttClient = MqttClientManager.createMqttClient(
        routeNumber: _routeNumber,
        driverId: _driverId,
        driverName: _driverName,
      );

      // Set up callbacks
      _mqttClient!.onConnected = () {
        _isConnected = true;
        debugPrint('✅ MQTT Client Connected for Route $_routeNumber');
        if (_onConnected != null) _onConnected!();
      };

      _mqttClient!.onDisconnected = () {
        _isConnected = false;
        debugPrint('❌ MQTT Client Disconnected');
        if (_onDisconnected != null) _onDisconnected!();
      };

      _mqttClient!.onAutoReconnect = () {
        debugPrint('🔄 MQTT Auto-reconnecting...');
        if (_onReconnecting != null) _onReconnecting!();
      };

      _mqttClient!.onSubscribed = (String topic) {
        debugPrint('✅ Subscribed to $topic');
      };

      // Connect to broker
      debugPrint('🔌 Connecting to MQTT broker for Route $_routeNumber...');
      final connectResult = await _mqttClient!.connect();

      if (connectResult?.state == MqttConnectionState.connected) {
        _isConnected = true;
        debugPrint('✅ MQTT Connected successfully!');

        // Subscribe to relevant topics
        _subscribeToTopics();

        return true;
      } else {
        debugPrint('❌ MQTT Connection failed:');
        _isConnected = false;
        return false;
      }
    } catch (e) {
      debugPrint('❌ MQTT connection exception: $e');
      _isConnected = false;
      return false;
    }
  }

  // Disconnect from MQTT broker
  void disconnect() {
    try {
      _mqttClient?.disconnect();
      _isConnected = false;
      debugPrint('🔌 MQTT Disconnected by request');
    } catch (e) {
      debugPrint('❌ Error disconnecting from MQTT: $e');
    }
  }

  // Subscribe to relevant topics
  void _subscribeToTopics() {
    if (_mqttClient != null && _isConnected) {
      // Subscribe to route-specific topics
      _mqttClient!
          .subscribe('route/$_routeNumber/commands', MqttQos.atLeastOnce);
    }
  }

  // Publish driver status
  void publishDriverStatus(
    String status, {
    double? latitude,
    double? longitude,
    double? heading,
    double? accuracy,
  }) {
    if (!_isConnected || _mqttClient == null) return;

    try {
      final statusData = MqttClientManager.buildStatusMessage(
        status: status,
        driverId: _driverId,
        driverName: _driverName,
        routeNumber: _routeNumber,
        latitude: latitude,
        longitude: longitude,
        heading: heading,
        accuracy: accuracy,
      );

      final message = MqttClientPayloadBuilder();
      message.addString(jsonEncode(statusData));

      _mqttClient!.publishMessage(
        'route/$_routeNumber/status',
        MqttQos.atLeastOnce,
        message.payload!,
      );

      debugPrint('📊 Published driver status: $status');
    } catch (e) {
      debugPrint('❌ Error publishing status: $e');
    }
  }

  // Publish location data
  void publishLocation(loc.LocationData location) {
    if (!_isConnected || _mqttClient == null) return;

    try {
      final locationData = MqttClientManager.buildLocationMessage(
        latitude: location.latitude!,
        longitude: location.longitude!,
        driverId: _driverId,
        driverName: _driverName,
        routeNumber: _routeNumber,
        speed: location.speed,
        heading: location.heading,
        accuracy: location.accuracy,
      );

      final message = MqttClientPayloadBuilder();
      message.addString(jsonEncode(locationData));

      _mqttClient!.publishMessage(
        'route/$_routeNumber/location',
        MqttQos.atLeastOnce,
        message.payload!,
      );

      debugPrint(
          '📍 Published location: ${location.latitude}, ${location.longitude}');
    } catch (e) {
      debugPrint('❌ Error publishing location: $e');
    }
  }

  // Background MQTT methods
  static Future<void> startBackgroundMqtt({
    required String routeNumber,
    required String driverId,
    required String driverName,
  }) async {
    try {
      // Create and configure background client
      _backgroundMqttClient = MqttClientManager.createMqttClient(
        routeNumber: routeNumber,
        driverId: driverId,
        driverName: driverName,
        isBackground: true,
      );

      // Connect to broker
      await _backgroundMqttClient!.connect();

      if (_backgroundMqttClient!.connectionStatus!.state ==
          MqttConnectionState.connected) {
        debugPrint('🌐 Background MQTT connected');

        // Publish active status
        publishBackgroundDriverStatus(
          routeNumber: routeNumber,
          driverId: driverId,
          driverName: driverName,
          status: AppConstants.statusActive,
        );

        return;
      }

      debugPrint('❌ Background MQTT connection failed');
    } catch (e) {
      debugPrint('❌ Background MQTT error: $e');
    }
  }

  static void stopBackgroundMqtt({
    required String routeNumber,
    required String driverId,
    required String driverName,
  }) {
    try {
      publishBackgroundDriverStatus(
        routeNumber: routeNumber,
        driverId: driverId,
        driverName: driverName,
        status: AppConstants.statusOffline,
      );

      _backgroundMqttClient?.disconnect();
      _backgroundMqttClient = null;

      debugPrint('🌐 Background MQTT disconnected');
    } catch (e) {
      debugPrint('❌ Background MQTT disconnect error: $e');
    }
  }

  static void publishBackgroundDriverStatus({
    required String routeNumber,
    required String driverId,
    required String driverName,
    required String status,
  }) {
    if (_backgroundMqttClient?.connectionStatus?.state !=
        MqttConnectionState.connected) return;

    try {
      final statusData = MqttClientManager.buildStatusMessage(
        status: status,
        driverId: driverId,
        driverName: driverName,
        routeNumber: routeNumber,
      );

      final message = MqttClientPayloadBuilder();
      message.addString(jsonEncode(statusData));

      _backgroundMqttClient!.publishMessage(
        'route/$routeNumber/status',
        MqttQos.atLeastOnce,
        message.payload!,
      );

      debugPrint('🌐 Background published status: $status');
    } catch (e) {
      debugPrint('❌ Background status publish error: $e');
    }
  }

  static void publishBackgroundLocation({
    required String routeNumber,
    required String driverId,
    required String driverName,
    required loc.LocationData location,
  }) {
    if (_backgroundMqttClient?.connectionStatus?.state !=
        MqttConnectionState.connected) return;

    try {
      final locationData = MqttClientManager.buildLocationMessage(
        latitude: location.latitude!,
        longitude: location.longitude!,
        driverId: driverId,
        driverName: driverName,
        routeNumber: routeNumber,
        speed: location.speed,
        heading: location.heading,
        accuracy: location.accuracy,
      );

      final message = MqttClientPayloadBuilder();
      message.addString(jsonEncode(locationData));

      _backgroundMqttClient!.publishMessage(
        'route/$routeNumber/location',
        MqttQos.atLeastOnce,
        message.payload!,
      );
    } catch (e) {
      debugPrint('❌ Background location publish error: $e');
    }
  }
}
