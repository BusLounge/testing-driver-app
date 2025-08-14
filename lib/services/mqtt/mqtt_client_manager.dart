import 'dart:convert';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../../src/config/mqtt_config.dart';
import '../../src/constants/app_constants.dart';

/// Manages the creation and configuration of MQTT clients
class MqttClientManager {
  /// Creates a configured MQTT client for foreground use
  static MqttServerClient createMqttClient({
    required String routeNumber,
    required String driverId,
    required String driverName,
    bool isBackground = false,
  }) {
    final clientId = isBackground
        ? MqttConfig.generateBackgroundClientId(routeNumber, driverId)
        : MqttConfig.generateClientId(routeNumber, driverId);

    final client = MqttServerClient.withPort(
      MqttConfig.serverAddress,
      clientId,
      MqttConfig.port,
    );

    // Configure client
    client.secure = MqttConfig.useTls;
    client.useWebSocket = MqttConfig.useWebSocket;
    client.keepAlivePeriod = MqttConfig.keepAlivePeriod;
    client.autoReconnect = MqttConfig.autoReconnect;
    client.resubscribeOnAutoReconnect = MqttConfig.resubscribeOnAutoReconnect;

    // Set up last will message for graceful disconnects
    if (!isBackground) {
      final offlineMessage = {
        'status': AppConstants.statusOffline,
        'timestamp': DateTime.now().toIso8601String(),
        'driverId': driverId,
        'driverName': driverName,
        'routeNo': routeNumber,
        'reason': 'connection_lost',
        'messageType': AppConstants.messageTypeStatus
      };

      final willTopic = 'route/$routeNumber/status';
      final willMessage = jsonEncode(offlineMessage);

      client.connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .withWillTopic(willTopic)
          .withWillMessage(willMessage)
          .withWillQos(MqttQos.atLeastOnce)
          .startClean();
    }

    return client;
  }

  /// Builds a status message payload
  static Map<String, dynamic> buildStatusMessage({
    required String status,
    required String driverId,
    required String driverName,
    required String routeNumber,
    double? latitude,
    double? longitude,
    double? heading,
    double? accuracy,
  }) {
    final message = <String, dynamic>{
      'status': status,
      'timestamp': DateTime.now().toIso8601String(),
      'driverId': driverId,
      'driverName': driverName,
      'routeNo': routeNumber,
      'messageType': AppConstants.messageTypeStatus,
    };

    // Include location data if available
    if (latitude != null && longitude != null) {
      message['lat'] = latitude;
      message['lng'] = longitude;
      message['heading'] = heading ?? 0.0;
      message['speed'] = 0.0; // Set speed to 0 when offline
      message['accuracy'] = accuracy ?? 0.0;
      message['preserveLocation'] = true;
    }

    return message;
  }

  /// Builds a location message payload
  static Map<String, dynamic> buildLocationMessage({
    required double latitude,
    required double longitude,
    required String driverId,
    required String driverName,
    required String routeNumber,
    double? speed,
    double? heading,
    double? accuracy,
  }) {
    return <String, dynamic>{
      'lat': latitude,
      'lng': longitude,
      'timestamp': DateTime.now().toIso8601String(),
      'speed': (speed ?? 0.0) * 3.6, // Convert m/s to km/h
      'heading': heading ?? 0.0,
      'accuracy': accuracy ?? 0.0,
      'driverId': driverId,
      'driverName': driverName,
      'routeNo': routeNumber,
      'messageType': AppConstants.messageTypeLocation
    };
  }
}