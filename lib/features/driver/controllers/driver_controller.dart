import 'dart:async';
import 'package:flutter/material.dart';
import 'package:location/location.dart' as loc;

import '../../../shared/models/driver_data.dart';
import '../../../features/location/models/location_data.dart' as app_location;
import '../../../features/location/services/location_service.dart';
// Temporarily commented out for testing
// import '../../../services/background/background_service.dart' as bg_service;
import '../../../services/mqtt/mqtt_service.dart';
import '../../../services/permissions/permission_service.dart';
import '../../../src/constants/route_constants.dart';

/// Controller for managing driver state and business logic
class DriverController extends ChangeNotifier {
  // Text controllers for forms
  final TextEditingController driverIdController = TextEditingController();
  final TextEditingController driverNameController = TextEditingController();

  // Services
  final LocationService _locationService = LocationService();
  final MqttService _mqttService = MqttService();
  final PermissionService _permissionService = PermissionService();

  // Location data
  app_location.LocationData? _currentLocation;
  StreamSubscription<app_location.LocationData>? _locationSubscription;

  // Driver State
  DriverData _driverData = DriverData(
    id: '',
    name: '',
    routeNumber: '',
  );

  // App State
  bool _isTracking = false;
  bool _isMqttConnected = false;
  bool _isBackgroundServiceRunning = false;
  String _statusMessage =
      "📍 Welcome! Setup your driver information to start tracking";
  DateTime? _lastBackgroundUpdate;

  // Getters
  DriverData get driverData => _driverData;
  bool get isTracking => _isTracking;
  bool get isMqttConnected => _isMqttConnected;
  bool get isBackgroundServiceRunning => _isBackgroundServiceRunning;
  String get statusMessage => _statusMessage;
  app_location.LocationData? get currentLocation => _currentLocation;
  DateTime? get lastBackgroundUpdate => _lastBackgroundUpdate;
  List<String> get availableRoutes => RouteConstants.availableRoutes;

  bool get isFormValid {
    return _driverData.routeNumber.isNotEmpty &&
        _driverData.id.isNotEmpty &&
        _driverData.name.isNotEmpty;
  }

  @override
  void dispose() {
    driverIdController.dispose();
    driverNameController.dispose();
    _locationSubscription?.cancel();
    _mqttService.disconnect();
    super.dispose();
  }

  /// Initialize the controller
  Future<void> initialize() async {
    try {
      // Initialize location service
      await _locationService.initialize();

      // Set up location listener
      _setupLocationListener();

      // Check background service status
      await _checkBackgroundService();

      // Set up timer to check background service periodically
      Timer.periodic(Duration(seconds: 10), (_) => _checkBackgroundService());

      // Update text controllers with current values (if any)
      driverIdController.text = _driverData.id;
      driverNameController.text = _driverData.name;

      _updateStatusMessage(
          "📍 Location ready - Select route and enter your details");
    } catch (e) {
      _updateStatusMessage("❌ Setup failed: $e");
      debugPrint("Controller initialization error: $e");
    }

    notifyListeners();
  }

  /// Set up location listener
  void _setupLocationListener() {
    _locationSubscription =
        _locationService.locationStream.listen((locationData) {
      _currentLocation = locationData;

      if (_isTracking && _isMqttConnected) {
        // Format speed for display
        final speed = (locationData.speed ?? 0) * 3.6; // m/s to km/h
        _updateStatusMessage(
            "🚌 Route ${_driverData.routeNumber} Live - Speed: ${speed.toStringAsFixed(1)} km/h" +
                (_isBackgroundServiceRunning ? " (Background Active)" : ""));

        // Publish location update using existing service
        // Convert app_location.LocationData to loc.LocationData for mqtt service
        final loc.LocationData mqttLocationData = loc.LocationData.fromMap({
          'latitude': locationData.latitude,
          'longitude': locationData.longitude,
          'speed': locationData.speed,
          'heading': locationData.heading,
          'accuracy': locationData.accuracy,
          'time': DateTime.now().millisecondsSinceEpoch.toDouble(),
        });

        _mqttService.publishLocation(mqttLocationData);
      }

      notifyListeners();
    });
  }

  /// Update driver information
  void updateDriverInfo({
    String? route,
    String? id,
    String? name,
  }) {
    debugPrint('🔧 Updating driver info: route=$route, id=$id, name=$name');
    debugPrint(
        '🔧 Current data: ${_driverData.id}, ${_driverData.name}, ${_driverData.routeNumber}');

    _driverData = DriverData(
      id: id ?? _driverData.id,
      name: name ?? _driverData.name,
      routeNumber: route ?? _driverData.routeNumber,
    );

    debugPrint(
        '🔧 New data: ${_driverData.id}, ${_driverData.name}, ${_driverData.routeNumber}');

    // Update text controllers
    driverIdController.text = _driverData.id;
    driverNameController.text = _driverData.name;

    // Update location service with driver context
    _locationService.setDriverContext(
      driverId: _driverData.id,
      driverName: _driverData.name,
      routeNumber: _driverData.routeNumber,
    );

    if (isFormValid) {
      _updateStatusMessage(
          "✅ Details updated - Ready to connect to Route ${_driverData.routeNumber}");
    } else {
      _updateStatusMessage("❌ Please complete all driver information fields");
    }

    notifyListeners();
  }

  /// Update status message
  void _updateStatusMessage(String message) {
    _statusMessage = message;
    notifyListeners();
  }

  /// Check background service status
  Future<void> _checkBackgroundService() async {
    try {
      // Temporarily commented out for testing
      // final isRunning = await bg_service.BackgroundService.isRunning();
      // Note: getLastUpdateTime not available in current BackgroundService
      // final lastUpdate = await bg_service.BackgroundService.getLastUpdateTime();

      _isBackgroundServiceRunning = false; // Temporarily set to false
      // _lastBackgroundUpdate = lastUpdate;

      notifyListeners();
    } catch (e) {
      debugPrint('Error checking background service: $e');
    }
  }

  /// Connect to MQTT server
  Future<void> connectMqtt() async {
    if (!isFormValid) {
      _updateStatusMessage("❌ Please complete driver information first");
      return;
    }

    try {
      _updateStatusMessage("🔄 Connecting to server...");

      // Initialize MQTT service with driver info
      _mqttService.initialize(
        routeNumber: _driverData.routeNumber,
        driverId: _driverData.id,
        driverName: _driverData.name,
        onConnected: () {
          _isMqttConnected = true;
          _updateStatusMessage(
              "🌐 Connected to server - Route ${_driverData.routeNumber} ready");
          _publishDriverStatus('online');
          notifyListeners();
        },
        onDisconnected: () {
          _isMqttConnected = false;
          _updateStatusMessage("❌ Disconnected from server");
          notifyListeners();
        },
        onReconnecting: () {
          _updateStatusMessage("🔄 Reconnecting to server...");
          notifyListeners();
        },
      );

      // Connect to MQTT server
      final connected = await _mqttService.connect();

      if (connected) {
        _isMqttConnected = true;
        _updateStatusMessage(
            "🌐 Connected to server - Route ${_driverData.routeNumber} ready");

        // Publish initial status
        _publishDriverStatus('online');
      } else {
        _updateStatusMessage("❌ Connection failed");
      }
    } catch (e) {
      _updateStatusMessage("❌ Connection failed: $e");
      debugPrint('MQTT Connection Error: $e');
    }

    notifyListeners();
  }

  /// Handle incoming MQTT messages (removed - not used with current MqttService)
  // Note: Current MqttService doesn't provide message stream functionality

  /// Publish driver status
  void _publishDriverStatus(String status) {
    if (!_isMqttConnected) return;

    _mqttService.publishDriverStatus(
      status,
      latitude: _currentLocation?.latitude,
      longitude: _currentLocation?.longitude,
      heading: _currentLocation?.heading,
      accuracy: _currentLocation?.accuracy,
    );

    debugPrint(
        'Published driver status: $status for Route ${_driverData.routeNumber}');
  }

  /// Request background permissions and show explanation dialog
  Future<bool> _requestBackgroundPermissions(BuildContext context) async {
    // Check if background permission is already granted
    bool hasBackgroundPermission =
        await _permissionService.hasBackgroundLocationPermission();

    if (hasBackgroundPermission) {
      return true;
    }

    // Request background permission with explanation
    return await _permissionService
        .showBackgroundPermissionDialogAndRequest(context);
  }

  /// Start tracking from UI (requires BuildContext for permission dialog)
  Future<void> startTrackingWithContext(BuildContext context) async {
    if (!isFormValid) {
      _updateStatusMessage(
          "❌ Please select route and fill all required fields");
      return;
    }

    // Request background permissions with explanation dialog
    bool hasPermission = await _requestBackgroundPermissions(context);
    if (!hasPermission) {
      _updateStatusMessage(
          "❌ Background location permission required for tracking");
      return;
    }

    await startTracking();
  }

  /// Start tracking (internal method, call startTrackingWithContext from UI)
  Future<void> startTracking() async {
    if (!isFormValid) {
      _updateStatusMessage(
          "❌ Please select route and fill all required fields");
      return;
    }

    // Check background permission
    bool hasBackgroundPermission =
        await _permissionService.hasBackgroundLocationPermission();
    if (!hasBackgroundPermission) {
      _updateStatusMessage(
          "❌ Background location permission required for tracking");
      return;
    }

    // Connect to MQTT if not connected
    if (!_isMqttConnected) {
      await connectMqtt();
      if (!_isMqttConnected) return;
    }

    _updateStatusMessage("🚌 Starting background location tracking...");

    try {
      // Temporarily commented out for testing
      // Initialize background service
      // await bg_service.BackgroundService.initialize();

      // Start background MQTT with driver info
      await MqttService.startBackgroundMqtt(
        routeNumber: _driverData.routeNumber,
        driverId: _driverData.id,
        driverName: _driverData.name,
      );

      // Start foreground tracking
      _locationService.setDriverContext(
        driverId: _driverData.id,
        driverName: _driverData.name,
        routeNumber: _driverData.routeNumber,
      );

      await _locationService.startTracking();

      _isTracking = true;
      _publishDriverStatus('active');

      _updateStatusMessage(
          "🚌 Route ${_driverData.routeNumber} - Tracking active");

      debugPrint(
          'Started tracking with background service for Route ${_driverData.routeNumber}');
    } catch (e) {
      _updateStatusMessage("❌ Failed to start tracking: $e");
      debugPrint("Error starting tracking: $e");
    }

    notifyListeners();
  }

  /// Stop tracking
  Future<void> stopTracking() async {
    if (!_isTracking) return;

    try {
      // Send offline status before stopping
      _publishDriverStatus('offline');

      // Stop background MQTT using existing service method
      MqttService.stopBackgroundMqtt(
        routeNumber: _driverData.routeNumber,
        driverId: _driverData.id,
        driverName: _driverData.name,
      );

      // Stop location tracking
      _locationService.stopTracking();

      _isTracking = false;
      _updateStatusMessage(
          "⏹️ Tracking stopped - Route ${_driverData.routeNumber} offline");

      debugPrint('Stopped tracking for Route ${_driverData.routeNumber}');
    } catch (e) {
      _updateStatusMessage("❌ Error stopping tracking: $e");
      debugPrint("Error stopping tracking: $e");
    }

    notifyListeners();
  }

  /// Show driver info dialog (this would be called from UI)
  Future<void> showDriverInfoDialog(BuildContext context) async {
    // This would be implemented in the UI layer
    // We're just providing the method signature for completeness
  }

  /// Show route info dialog (this would be called from UI)
  Future<void> showRouteInfoDialog(BuildContext context) async {
    // This would be implemented in the UI layer
    // We're just providing the method signature for completeness
  }

  /// Toggle tracking state
  Future<void> toggleTracking(BuildContext context) async {
    if (_isTracking) {
      await stopTracking();
    } else {
      await startTrackingWithContext(context);
    }
  }

  /// Toggle connection state
  Future<void> toggleConnection() async {
    if (_isMqttConnected) {
      _mqttService.disconnect();
      _isMqttConnected = false;
      _updateStatusMessage("❌ Disconnected from server");
    } else {
      await connectMqtt();
    }
  }
}
