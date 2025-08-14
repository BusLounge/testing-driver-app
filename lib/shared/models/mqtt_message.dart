import 'dart:convert';
import '../models/driver_data.dart';
import '../../features/location/models/location_data.dart';

/// Base model for all MQTT messages
abstract class MqttMessage {
  final DateTime timestamp;
  final String messageType;
  final String routeNumber;
  final String driverId;
  final String driverName;

  MqttMessage({
    required this.messageType,
    required this.routeNumber,
    required this.driverId,
    required this.driverName,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Convert to a map for MQTT publishing
  Map<String, dynamic> toMap();

  /// Convert to JSON string for MQTT payload
  String toJson() => jsonEncode(toMap());
}

/// Status message sent by drivers to indicate their status
class StatusMessage extends MqttMessage {
  final String status;
  final String? reason;
  final double? latitude;
  final double? longitude;
  final double? heading;
  final double? accuracy;
  final bool preserveLocation;

  StatusMessage({
    required this.status,
    required String routeNumber,
    required String driverId,
    required String driverName,
    this.reason,
    this.latitude,
    this.longitude,
    this.heading,
    this.accuracy,
    this.preserveLocation = false,
    DateTime? timestamp,
  }) : super(
          messageType: 'status',
          routeNumber: routeNumber,
          driverId: driverId,
          driverName: driverName,
          timestamp: timestamp,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'driverId': driverId,
      'driverName': driverName,
      'routeNo': routeNumber,
      'messageType': messageType,
    };

    // Add optional fields if present
    if (reason != null) map['reason'] = reason;
    
    // Add location data if available
    if (latitude != null && longitude != null) {
      map['lat'] = latitude;
      map['lng'] = longitude;
      map['heading'] = heading ?? 0.0;
      map['speed'] = 0.0; // Status messages with location use speed 0
      map['accuracy'] = accuracy ?? 0.0;
      map['preserveLocation'] = preserveLocation;
    }

    return map;
  }

  /// Create a StatusMessage from a map
  factory StatusMessage.fromMap(Map<String, dynamic> map) {
    return StatusMessage(
      status: map['status'] ?? 'offline',
      routeNumber: map['routeNo'] ?? '',
      driverId: map['driverId'] ?? '',
      driverName: map['driverName'] ?? '',
      reason: map['reason'],
      latitude: map['lat'] != null ? (map['lat'] as num).toDouble() : null,
      longitude: map['lng'] != null ? (map['lng'] as num).toDouble() : null,
      heading: map['heading'] != null ? (map['heading'] as num).toDouble() : null,
      accuracy: map['accuracy'] != null ? (map['accuracy'] as num).toDouble() : null,
      preserveLocation: map['preserveLocation'] ?? false,
      timestamp: map['timestamp'] != null 
          ? DateTime.tryParse(map['timestamp']) 
          : null,
    );
  }

  /// Create a status message from driver data
  factory StatusMessage.fromDriverData(
    DriverData driver, 
    String status, {
    String? reason,
    double? latitude,
    double? longitude,
    double? heading,
    double? accuracy,
    bool preserveLocation = false,
  }) {
    return StatusMessage(
      status: status,
      routeNumber: driver.routeNumber,
      driverId: driver.id,
      driverName: driver.name,
      reason: reason,
      latitude: latitude,
      longitude: longitude,
      heading: heading,
      accuracy: accuracy,
      preserveLocation: preserveLocation,
    );
  }
}

/// Location message sent by drivers to indicate their position
class LocationMessage extends MqttMessage {
  final double latitude;
  final double longitude;
  final double? speed;
  final double? heading;
  final double? accuracy;

  LocationMessage({
    required this.latitude,
    required this.longitude,
    required String routeNumber,
    required String driverId,
    required String driverName,
    this.speed,
    this.heading,
    this.accuracy,
    DateTime? timestamp,
  }) : super(
          messageType: 'location',
          routeNumber: routeNumber,
          driverId: driverId,
          driverName: driverName,
          timestamp: timestamp,
        );

  @override
  Map<String, dynamic> toMap() {
    return {
      'lat': latitude,
      'lng': longitude,
      'timestamp': timestamp.toIso8601String(),
      'speed': (speed ?? 0.0) * 3.6, // Convert m/s to km/h
      'heading': heading ?? 0.0,
      'accuracy': accuracy ?? 0.0,
      'driverId': driverId,
      'driverName': driverName,
      'routeNo': routeNumber,
      'messageType': messageType,
    };
  }

  /// Create a LocationMessage from a map
  factory LocationMessage.fromMap(Map<String, dynamic> map) {
    return LocationMessage(
      latitude: map['lat'] != null ? (map['lat'] as num).toDouble() : 0.0,
      longitude: map['lng'] != null ? (map['lng'] as num).toDouble() : 0.0,
      routeNumber: map['routeNo'] ?? '',
      driverId: map['driverId'] ?? '',
      driverName: map['driverName'] ?? '',
      speed: map['speed'] != null ? (map['speed'] as num).toDouble() / 3.6 : null, // Convert km/h to m/s
      heading: map['heading'] != null ? (map['heading'] as num).toDouble() : null,
      accuracy: map['accuracy'] != null ? (map['accuracy'] as num).toDouble() : null,
      timestamp: map['timestamp'] != null 
          ? DateTime.tryParse(map['timestamp']) 
          : null,
    );
  }

  /// Create a location message from driver data and location data
  factory LocationMessage.fromLocationData(
    LocationData locationData, 
    DriverData driver,
  ) {
    return LocationMessage(
      latitude: locationData.latitude,
      longitude: locationData.longitude,
      routeNumber: driver.routeNumber,
      driverId: driver.id,
      driverName: driver.name,
      speed: locationData.speed,
      heading: locationData.heading,
      accuracy: locationData.accuracy,
    );
  }
}

/// Command message sent to drivers from the server
class CommandMessage extends MqttMessage {
  final String command;
  final Map<String, dynamic>? parameters;

  CommandMessage({
    required this.command,
    required String routeNumber,
    required String driverId,
    required String driverName,
    this.parameters,
    DateTime? timestamp,
  }) : super(
          messageType: 'command',
          routeNumber: routeNumber,
          driverId: driverId,
          driverName: driverName,
          timestamp: timestamp,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'command': command,
      'timestamp': timestamp.toIso8601String(),
      'driverId': driverId,
      'driverName': driverName,
      'routeNo': routeNumber,
      'messageType': messageType,
    };

    if (parameters != null) {
      map['parameters'] = parameters;
    }

    return map;
  }

  /// Create a CommandMessage from a map
  factory CommandMessage.fromMap(Map<String, dynamic> map) {
    return CommandMessage(
      command: map['command'] ?? '',
      routeNumber: map['routeNo'] ?? '',
      driverId: map['driverId'] ?? '',
      driverName: map['driverName'] ?? '',
      parameters: map['parameters'] as Map<String, dynamic>?,
      timestamp: map['timestamp'] != null 
          ? DateTime.tryParse(map['timestamp']) 
          : null,
    );
  }
}

/// Factory to create MQTT messages from JSON or Map
class MqttMessageFactory {
  /// Create an MQTT message from a JSON string
  static MqttMessage? fromJson(String json) {
    try {
      final map = jsonDecode(json);
      return fromMap(map);
    } catch (e) {
      print('Error parsing MQTT message: $e');
      return null;
    }
  }

  /// Create an MQTT message from a Map
  static MqttMessage? fromMap(Map<String, dynamic> map) {
    final messageType = map['messageType'];
    
    switch (messageType) {
      case 'status':
        return StatusMessage.fromMap(map);
      case 'location':
        return LocationMessage.fromMap(map);
      case 'command':
        return CommandMessage.fromMap(map);
      default:
        print('Unknown message type: $messageType');
        return null;
    }
  }
}