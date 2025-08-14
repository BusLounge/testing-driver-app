import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:location/location.dart' as loc;

import '../../src/constants/app_constants.dart';
import '../../src/config/app_config.dart';
import '../mqtt/mqtt_service.dart';
import '../../features/location/services/location_service.dart';

/// Service to handle background location tracking
class BackgroundService {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize the background service
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    // Configure notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      description: AppConstants.notificationChannelDescription,
      importance: Importance.low,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Configure background service
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: AppConstants.notificationChannelId,
        initialNotificationTitle: 'Driver Location Service',
        initialNotificationContent: 'Initializing location sharing...',
        foregroundServiceNotificationId: AppConfig.notificationId,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );

    debugPrint('✅ Background service initialized');
  }

  /// Start background location tracking
  static Future<void> startTracking({
    required String routeNumber,
    required String driverId,
    required String driverName,
  }) async {
    final service = FlutterBackgroundService();
    
    // Start the service
    await service.startService();
    
    // Send tracking parameters to background service
    service.invoke(AppConstants.startTrackingCommand, {
      'route': routeNumber,
      'driverId': driverId,
      'driverName': driverName,
    });
    
    debugPrint('🚀 Background tracking service started for Route $routeNumber');
  }

  /// Stop background location tracking
  static Future<void> stopTracking() async {
    final service = FlutterBackgroundService();
    service.invoke(AppConstants.stopTrackingCommand);
    debugPrint('🛑 Background tracking service stopped');
  }

  /// Update background service notification status
  static void updateStatus(String status, String message) {
    final service = FlutterBackgroundService();
    service.invoke(AppConstants.updateStatusCommand, {
      'status': status,
      'message': message,
    });
    debugPrint('📊 Background service status updated: $status');
  }

  /// Check if background service is running
  static Future<bool> isRunning() async {
    final service = FlutterBackgroundService();
    return await service.isRunning();
  }
}

/// Background service entry point
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  
  // Driver context data
  String routeNumber = "";
  String driverId = "";
  String driverName = "";
  
  // Location instance for background
  loc.Location backgroundLocation = LocationService.getBackgroundLocationInstance();
  
  // Notification plugin
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Handle start tracking command
  service.on(AppConstants.startTrackingCommand).listen((event) async {
    if (event != null) {
      final data = event;
      routeNumber = data['route'];
      driverId = data['driverId'];
      driverName = data['driverName'];

      debugPrint('🚌 Background service starting for Route $routeNumber');

      // Start MQTT client for background
      await MqttService.startBackgroundMqtt(
        routeNumber: routeNumber,
        driverId: driverId,
        driverName: driverName,
      );

      // Configure location settings for background
      await backgroundLocation.changeSettings(
        accuracy: loc.LocationAccuracy.high,
        interval: AppConfig.locationUpdateIntervalMs,//.todouble() removed
        distanceFilter: AppConfig.locationDistanceFilterMeters.toDouble(),
      );
      
      // Enable background mode
      await backgroundLocation.enableBackgroundMode(enable: true);

      // Start location updates
      backgroundLocation.onLocationChanged.listen((loc.LocationData locationData) {
        // Publish location to MQTT
        MqttService.publishBackgroundLocation(
          routeNumber: routeNumber,
          driverId: driverId,
          driverName: driverName,
          location: locationData,
        );
      });

      // Update notification
      flutterLocalNotificationsPlugin.show(
        AppConfig.notificationId,
        'Route $routeNumber - Driver Active',
        'Sharing location with passengers...',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.notificationChannelId,
            AppConstants.notificationChannelName,
            icon: 'ic_bg_service_small',
            ongoing: true,
          ),
        ),
      );
      
      // Publish active status
      MqttService.publishBackgroundDriverStatus(
        routeNumber: routeNumber,
        driverId: driverId,
        driverName: driverName,
        status: AppConstants.statusActive,
      );
    }
  });

  // Handle stop tracking command
  service.on(AppConstants.stopTrackingCommand).listen((event) async {
    debugPrint('🛑 Background service stopping');
    
    // Stop MQTT
    MqttService.stopBackgroundMqtt(
      routeNumber: routeNumber,
      driverId: driverId,
      driverName: driverName,
    );
    
    service.stopSelf();
  });

  // Handle update status command
  service.on(AppConstants.updateStatusCommand).listen((event) async {
    if (event != null) {
      final data = event;
      flutterLocalNotificationsPlugin.show(
        AppConfig.notificationId,
        'Route $routeNumber - ${data['status']}',
        data['message'],
        const NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.notificationChannelId,
            AppConstants.notificationChannelName,
            icon: 'ic_bg_service_small',
            ongoing: true,
          ),
        ),
      );
    }
  });
}

/// iOS background handler
@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}