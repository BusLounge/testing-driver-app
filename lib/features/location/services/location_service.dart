import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:location/location.dart' as loc;
import '../../../services/permissions/permission_service.dart';
import '../../../src/config/app_config.dart';
import '../models/location_data.dart';

/// Service to handle all location-related functionality
class LocationService {
  // Location instance
  final loc.Location _location = loc.Location();

  // Current location data
  loc.LocationData? _currentLocationData;
  
  // Location stream subscription
  StreamSubscription<loc.LocationData>? _locationSubscription;
  
  // Location stream controller
  final StreamController<LocationData> _locationStreamController = 
      StreamController<LocationData>.broadcast();
  
  // Driver context
  String _driverId = '';
  String _driverName = '';
  String _routeNumber = '';
  
  // Service status
  bool _isInitialized = false;
  bool _isTracking = false;

  // Singleton pattern
  static final LocationService _instance = LocationService._internal();
  
  factory LocationService() {
    return _instance;
  }
  
  LocationService._internal();

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isTracking => _isTracking;
  loc.LocationData? get currentLocationData => _currentLocationData;
  Stream<LocationData> get locationStream => _locationStreamController.stream;

  /// Initialize the location service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Check if location service is enabled
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        debugPrint('🔍 Location service not enabled, requesting...');
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          debugPrint('❌ Location service disabled by user');
          return false;
        }
      }

      // Check location permission
      loc.PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == loc.PermissionStatus.denied) {
        debugPrint('🔍 Location permission not granted, requesting...');
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != loc.PermissionStatus.granted) {
          debugPrint('❌ Location permission denied by user');
          return false;
        }
      }

      // Background permission is handled by PermissionService in the UI layer
      // We only check it here but don't show dialog (that should happen in UI)
      final permissionService = PermissionService();
      final hasBackgroundPermission =
          await permissionService.hasBackgroundLocationPermission();

      if (!hasBackgroundPermission) {
        debugPrint('⚠️ Background location permission not granted.');
        debugPrint('⚠️ Background tracking will not work when app is closed.');
        // We continue anyway - UI will handle requesting this permission
      }

      // Configure location settings
      await _location.changeSettings(
        accuracy: loc.LocationAccuracy.high,
        interval: AppConfig.locationUpdateIntervalMs,
        distanceFilter: AppConfig.locationDistanceFilterMeters.toDouble(),
      );

      // Enable background mode for location
      try {
        await _location.enableBackgroundMode(enable: true);
        debugPrint('✅ Background mode enabled for location');
      } catch (e) {
        debugPrint('⚠️ Could not enable background mode: $e');
        // Continue anyway, background tracking may not work
      }

      _isInitialized = true;
      debugPrint('✅ Location service initialized successfully');
      return true;
    } catch (e) {
      debugPrint('❌ Error initializing location service: $e');
      return false;
    }
  }

  /// Set driver context for location data
  void setDriverContext({
    required String driverId,
    required String driverName,
    required String routeNumber,
  }) {
    _driverId = driverId;
    _driverName = driverName;
    _routeNumber = routeNumber;
  }

  /// Get the current location once
  Future<LocationData?> getCurrentLocation() async {
    if (!_isInitialized) {
      bool initialized = await initialize();
      if (!initialized) return null;
    }
    
    try {
      final locationData = await _location.getLocation();
      _currentLocationData = locationData;
      
      final driverLocationData = LocationData.fromLocationData(
        locationData: locationData,
        driverId: _driverId,
        driverName: _driverName,
        routeNumber: _routeNumber,
      );
      
      return driverLocationData;
    } catch (e) {
      debugPrint('❌ Error getting current location: $e');
      return null;
    }
  }

  /// Start continuous location tracking
  Future<bool> startTracking() async {
    if (_isTracking) return true;
    
    if (!_isInitialized) {
      bool initialized = await initialize();
      if (!initialized) return false;
    }
    
    try {
      // Get initial location
      final initialLocation = await _location.getLocation();
      _currentLocationData = initialLocation;
      
      // Add to stream if driver context is set
      if (_driverId.isNotEmpty && _routeNumber.isNotEmpty) {
        final driverLocationData = LocationData.fromLocationData(
          locationData: initialLocation,
          driverId: _driverId,
          driverName: _driverName,
          routeNumber: _routeNumber,
        );
        
        _locationStreamController.add(driverLocationData);
      }
      
      // Start location updates
      _locationSubscription = _location.onLocationChanged.listen((locationData) {
        _currentLocationData = locationData;
        
        // Add to stream if driver context is set
        if (_driverId.isNotEmpty && _routeNumber.isNotEmpty) {
          final driverLocationData = LocationData.fromLocationData(
            locationData: locationData,
            driverId: _driverId,
            driverName: _driverName,
            routeNumber: _routeNumber,
          );
          
          _locationStreamController.add(driverLocationData);
        }
      });
      
      _isTracking = true;
      debugPrint('✅ Location tracking started');
      return true;
    } catch (e) {
      debugPrint('❌ Error starting location tracking: $e');
      return false;
    }
  }

  /// Stop location tracking
  void stopTracking() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _isTracking = false;
    debugPrint('🛑 Location tracking stopped');
  }

  /// Enable background mode for location
  Future<bool> enableBackgroundMode() async {
    try {
      await _location.enableBackgroundMode(enable: true);
      debugPrint('✅ Location background mode enabled');
      return true;
    } catch (e) {
      debugPrint('❌ Error enabling location background mode: $e');
      return false;
    }
  }

  /// Dispose resources
  void dispose() {
    stopTracking();
    _locationStreamController.close();
  }
  
  /// Get a background location instance
  /// This is used by the background service
  static loc.Location getBackgroundLocationInstance() {
    return loc.Location();
  }
}