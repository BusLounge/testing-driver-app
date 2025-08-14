import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

/// Service to handle all permission-related functionality
class PermissionService {
  // Singleton pattern
  static final PermissionService _instance = PermissionService._internal();
  
  factory PermissionService() {
    return _instance;
  }
  
  PermissionService._internal();

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    try {
      final status = await ph.Permission.location.request();
      debugPrint('📱 Location permission status: $status');
      return status.isGranted;
    } catch (e) {
      debugPrint('❌ Error requesting location permission: $e');
      return false;
    }
  }

  /// Request background location permission (should be called after showing explanation)
  Future<bool> requestBackgroundLocationPermission() async {
    try {
      // First verify foreground location is granted
      final locationStatus = await ph.Permission.location.status;
      if (!locationStatus.isGranted) {
        debugPrint('❌ Foreground location permission not granted, requesting it first');
        final granted = await requestLocationPermission();
        if (!granted) {
          debugPrint('❌ Foreground location permission denied');
          return false;
        }
      }
      
      // Then request background location
      final backgroundStatus = await ph.Permission.locationAlways.request();
      debugPrint('🌍 Background location permission status: $backgroundStatus');
      return backgroundStatus.isGranted;
    } catch (e) {
      debugPrint('❌ Error requesting background location permission: $e');
      return false;
    }
  }

  /// Show background permission explanation dialog and request if user agrees
  Future<bool> showBackgroundPermissionDialogAndRequest(BuildContext context) async {
    // First check current status
    final hasBackground = await hasBackgroundLocationPermission();
    if (hasBackground) {
      debugPrint('✅ Background location already granted');
      return true;
    }
    
    // Check if foreground location is granted
    final hasForeground = await hasLocationPermission();
    if (!hasForeground) {
      debugPrint('❌ Foreground location not granted');
      final granted = await requestLocationPermission();
      if (!granted) {
        return false;
      }
    }
    
    // Show explanation dialog
    final userConsented = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Background Location Needed'),
        content: const Text(
          'This app needs access to location when in background to track your route even when the app is closed or minimized.\n\n'
          'This helps passengers see your real-time location on the route map.\n\n'
          'On the next screen, please select "Allow all the time".'
        ),
        actions: [
          TextButton(
            child: const Text('Deny'),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text('Continue'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ) ?? false;
    
    if (!userConsented) {
      debugPrint('❌ User denied background location explanation dialog');
      return false;
    }
    
    // Request background permission
    final granted = await requestBackgroundLocationPermission();
    return granted;
  }

  /// Request notification permission
  Future<bool> requestNotificationPermission() async {
    try {
      final status = await ph.Permission.notification.request();
      debugPrint('🔔 Notification permission status: $status');
      return status.isGranted;
    } catch (e) {
      debugPrint('❌ Error requesting notification permission: $e');
      return false;
    }
  }

  /// Request all required permissions for the app
  Future<Map<String, bool>> requestAllPermissions() async {
    final results = <String, bool>{};
    
    // Request location
    results['location'] = await requestLocationPermission();
    
    // Background location is requested later with explanation
    results['backgroundLocation'] = await hasBackgroundLocationPermission();
    
    // Request notification
    results['notification'] = await requestNotificationPermission();
    
    return results;
  }

  /// Check if location permission is granted
  Future<bool> hasLocationPermission() async {
    return await ph.Permission.location.isGranted;
  }

  /// Check if background location permission is granted
  Future<bool> hasBackgroundLocationPermission() async {
    return await ph.Permission.locationAlways.isGranted;
  }

  /// Check if notification permission is granted
  Future<bool> hasNotificationPermission() async {
    return await ph.Permission.notification.isGranted;
  }
}