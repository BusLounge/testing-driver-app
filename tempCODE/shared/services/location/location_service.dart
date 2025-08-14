import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'models/location_data.dart';
import 'models/address_data.dart';
import 'exceptions/location_exception.dart';

class LocationService {
  // Singleton pattern
  static final LocationService _instance = LocationService._internal();
  
  factory LocationService() {
    return _instance;
  }
  
  LocationService._internal();

  // Stream controller for location updates
  final StreamController<LocationData> _locationController = 
      StreamController<LocationData>.broadcast();

  // Location tracking state
  bool _isTracking = false;
  StreamSubscription<Position>? _positionStreamSubscription;

  // Public stream getter
  Stream<LocationData> get locationStream => _locationController.stream;
  bool get isTracking => _isTracking;

  // Check and request location permissions
  Future<bool> checkPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // Test if location services are enabled
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw LocationException('Location services are disabled');
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw LocationException('Location permissions are denied');
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw LocationException(
          'Location permissions are permanently denied',
          code: 'PERMISSION_DENIED_FOREVER'
        );
      }

      return true;
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException('Failed to check location permission: ${e.toString()}');
    }
  }

  // Get current location
  Future<LocationData> getCurrentLocation() async {
    try {
      await checkPermission();
      
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      
      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        heading: position.heading,
        speed: position.speed,
        timestamp: position.timestamp,
      );
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException('Failed to get current location: ${e.toString()}');
    }
  }

  // Start location tracking
  Future<void> startLocationTracking() async {
    if (_isTracking) return;

    try {
      await checkPermission();
      
      _positionStreamSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        )
      ).listen((Position position) {
        final locationData = LocationData(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
          altitude: position.altitude,
          heading: position.heading,
          speed: position.speed,
          timestamp: position.timestamp,
        );
        
        _locationController.add(locationData);
      });
      
      _isTracking = true;
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException('Failed to start location tracking: ${e.toString()}');
    }
  }

  // Stop location tracking
  void stopLocationTracking() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _isTracking = false;
  }

  // Get address from coordinates (reverse geocoding)
  Future<AddressData> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      
      if (placemarks.isEmpty) {
        return AddressData();
      }
      
      final placemark = placemarks.first;
      return AddressData(
        name: placemark.name,
        street: placemark.street,
        city: placemark.locality,
        state: placemark.administrativeArea,
        country: placemark.country,
        postalCode: placemark.postalCode,
        formattedAddress: '${placemark.street}, ${placemark.locality}, ${placemark.country}',
      );
    } catch (e) {
      throw LocationException('Failed to get address: ${e.toString()}');
    }
  }

  // Get coordinates from address (forward geocoding)
  Future<LocationData> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      
      if (locations.isEmpty) {
        throw LocationException('No coordinates found for the address');
      }
      
      final location = locations.first;
      return LocationData(
        latitude: location.latitude,
        longitude: location.longitude,
      );
    } catch (e) {
      throw LocationException('Failed to get coordinates: ${e.toString()}');
    }
  }

  // Calculate distance between two points in meters
  double calculateDistance(
    double startLatitude, 
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  // Dispose resources
  void dispose() {
    stopLocationTracking();
    _locationController.close();
  }
}