import 'package:flutter/foundation.dart';

/// Model representing driver information
class DriverData {
  final String id;
  final String name;
  final String routeNumber;
  final DateTime? lastActive;
  final DriverStatus status;

  /// Constructor with required fields and optional status
  DriverData({
    required this.id,
    required this.name,
    required this.routeNumber,
    this.lastActive,
    this.status = DriverStatus.offline,
  });

  /// Create a copy with updated fields
  DriverData copyWith({
    String? id,
    String? name,
    String? routeNumber,
    DateTime? lastActive,
    DriverStatus? status,
  }) {
    return DriverData(
      id: id ?? this.id,
      name: name ?? this.name,
      routeNumber: routeNumber ?? this.routeNumber,
      lastActive: lastActive ?? this.lastActive,
      status: status ?? this.status,
    );
  }

  /// Convert to a map for storage or transmission
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'routeNumber': routeNumber,
      'lastActive': lastActive?.toIso8601String(),
      'status': status.toString().split('.').last,
    };
  }

  /// Create a DriverData object from a map
  factory DriverData.fromMap(Map<String, dynamic> map) {
    return DriverData(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      routeNumber: map['routeNumber'] ?? '',
      lastActive: map['lastActive'] != null 
          ? DateTime.tryParse(map['lastActive']) 
          : null,
      status: _statusFromString(map['status']),
    );
  }

  /// Helper method to convert string to DriverStatus enum
  static DriverStatus _statusFromString(String? statusStr) {
    if (statusStr == null) return DriverStatus.offline;
    
    try {
      return DriverStatus.values.firstWhere(
        (e) => e.toString().split('.').last == statusStr,
        orElse: () => DriverStatus.offline,
      );
    } catch (e) {
      debugPrint('Error parsing driver status: $e');
      return DriverStatus.offline;
    }
  }

  /// Check if driver info is valid for tracking
  bool get isValid => 
      id.isNotEmpty && name.isNotEmpty && routeNumber.isNotEmpty;
}

/// Enum representing the driver's current status
enum DriverStatus {
  offline,
  online,
  active,
  paused,
  onBreak,
  endOfShift,
}

/// Extension to add helper methods to DriverStatus enum
extension DriverStatusExtension on DriverStatus {
  /// Get a user-friendly display name for the status
  String get displayName {
    switch (this) {
      case DriverStatus.offline:
        return 'Offline';
      case DriverStatus.online:
        return 'Online';
      case DriverStatus.active:
        return 'Active';
      case DriverStatus.paused:
        return 'Paused';
      case DriverStatus.onBreak:
        return 'On Break';
      case DriverStatus.endOfShift:
        return 'End of Shift';
    }
  }

  /// Check if this status indicates the driver is actively tracking
  bool get isActive => this == DriverStatus.active;
  
  /// Check if this status indicates the driver is connected but not tracking
  bool get isOnline => this == DriverStatus.online;
  
  /// Check if this status indicates the driver is temporarily unavailable
  bool get isPaused => 
      this == DriverStatus.paused || 
      this == DriverStatus.onBreak;
}