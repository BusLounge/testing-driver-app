import 'package:flutter/material.dart';
import 'features/driver/screens/driver_home_screen.dart';
import 'services/permissions/permission_service.dart';
import 'services/config/server_config_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize server configuration service
  final serverConfigService = ServerConfigService();
  await serverConfigService.initialize();
  debugPrint('🔧 Server configuration initialized');

  // Initialize permission service and request foreground permissions only
  final permissionService = PermissionService();
  final permissions = await permissionService.requestAllPermissions();

  // Print permission status
  debugPrint('📱 Location permission: ${permissions['location']}');
  debugPrint(
      '🌍 Background location permission: ${permissions['backgroundLocation']}');
  debugPrint('🔔 Notification permission: ${permissions['notification']}');

  // Do NOT initialize background service here
  // It will be initialized when needed after permissions are granted

  runApp(const DriverApp());
}

/// Main application widget
class DriverApp extends StatelessWidget {
  const DriverApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bus Driver Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 27, 24, 211)),
        useMaterial3: true,
      ),
      home: const DriverHomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
