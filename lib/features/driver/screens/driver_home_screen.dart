import 'package:flutter/material.dart';

import '../controllers/driver_controller.dart';
import '../widgets/driver_info_dialog.dart';
import '../widgets/route_info_dialog.dart';
import '../widgets/control_buttons.dart';
import '../widgets/status_cards/connection_status_card.dart';
// Temporarily commented out for testing
// import '../widgets/status_cards/background_service_card.dart';
import '../widgets/status_cards/driver_info_card.dart';
import '../widgets/status_cards/route_status_card.dart';
import '../widgets/status_cards/location_display_card.dart';
import '../../../services/permissions/permission_service.dart';
import '../../settings/pages/settings_page.dart';

/// Main driver home screen
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({Key? key}) : super(key: key);

  @override
  _DriverHomeScreenState createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  late DriverController _driverController;
  final PermissionService _permissionService = PermissionService();
  bool _permissionsChecked = false;
  bool _isCheckingPermissions = false;

  @override
  void initState() {
    super.initState();
    _driverController = DriverController();
    _driverController.addListener(_onControllerUpdate);
    _driverController.initialize();

    // Check permissions after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermissions();
    });
  }

  Future<void> _checkPermissions() async {
    if (_permissionsChecked || _isCheckingPermissions) return;

    setState(() => _isCheckingPermissions = true);

    // Check if we need to request background location
    final hasBackgroundLocation =
        await _permissionService.hasBackgroundLocationPermission();

    if (!hasBackgroundLocation) {
      // Show background permission dialog after a short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _showBackgroundPermissionDialog();
        }
      });
    } else {
      setState(() {
        _permissionsChecked = true;
        _isCheckingPermissions = false;
      });
    }
  }

  Future<void> _showBackgroundPermissionDialog() async {
    final userConsented = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Background Location Needed'),
            content: const Text(
                'This app needs access to location when in background to track your route even when the app is closed or minimized.\n\n'
                'This helps passengers see your real-time location on the route map.\n\n'
                'On the next screen, please select "Allow all the time".'),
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
        ) ??
        false;

    if (userConsented && mounted) {
      final granted =
          await _permissionService.requestBackgroundLocationPermission();

      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Background location permission denied. Some features may not work properly.'),
            duration: Duration(seconds: 5),
          ),
        );
      }
    }

    setState(() {
      _permissionsChecked = true;
      _isCheckingPermissions = false;
    });
  }

  @override
  void dispose() {
    _driverController.removeListener(_onControllerUpdate);
    _driverController.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      title: Row(
        children: [
          Expanded(
            child: Text(_driverController.isFormValid
                ? 'Route ${_driverController.driverData.routeNumber} Driver'
                : 'Bus Driver Tracker'),
          ),
          if (_driverController.isBackgroundServiceRunning) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'BG',
                style: TextStyle(
                  color: Colors.green[800],
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () => _showSettingsPage(),
          tooltip: 'Settings',
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _showDriverInfoDialog(),
          tooltip: 'Edit Driver Info',
        ),
        IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: () => _showRouteInfoDialog(),
          tooltip: 'Route Information',
        ),
      ],
    );
  }

  /// Build the main body
  Widget _buildBody() {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              // Temporarily commented out for testing
              // BackgroundServiceCard(
              //   isRunning: _driverController.isBackgroundServiceRunning,
              // ),

              // if (_driverController.isBackgroundServiceRunning)
              //   const SizedBox(height: 16),

              // Driver Info Card
              DriverInfoCard(
                isFormValid: _driverController.isFormValid,
                selectedRoute: _driverController.driverData.routeNumber,
                driverId: _driverController.driverData.id,
                driverName: _driverController.driverData.name,
                onShowDriverInfoDialog: () => _showDriverInfoDialog(),
              ),

              const SizedBox(height: 20),

              // Connection Status Card
              ConnectionStatusCard(
                isConnected: _driverController.isMqttConnected,
                isBackgroundServiceRunning:
                    _driverController.isBackgroundServiceRunning,
                statusMessage: _driverController.statusMessage,
              ),

              const SizedBox(height: 20),

              // Route Status Card
              RouteStatusCard(
                selectedRoute: _driverController.driverData.routeNumber,
                isTracking: _driverController.isTracking,
              ),

              const SizedBox(height: 20),

              // Location Display Card
              LocationDisplayCard(
                currentLocation: _driverController.currentLocation,
              ),

              const SizedBox(height: 30),

              // Control Buttons
              ControlButtons(
                isTracking: _driverController.isTracking,
                isFormValid: _driverController.isFormValid,
                isMqttConnected: _driverController.isMqttConnected,
                onStartTracking: () =>
                    _driverController.startTrackingWithContext(context),
                onStopTracking: _driverController.stopTracking,
                onConnectMqtt: _driverController.connectMqtt,
                onShowDriverInfoDialog: () => _showDriverInfoDialog(),
              ),

              const SizedBox(height: 20), // Extra space at bottom
            ],
          ),
        ),

        // Permission checking overlay
        if (_isCheckingPermissions)
          Container(
            color: Colors.black.withOpacity(0.1),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }

  /// Show driver information dialog
  void _showDriverInfoDialog() {
    String selectedRoute = _driverController.driverData.routeNumber;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return DriverInfoDialog(
          selectedRoute: _driverController.driverData.routeNumber,
          driverId: _driverController.driverData.id,
          driverName: _driverController.driverData.name,
          availableRoutes: _driverController.availableRoutes,
          driverIdController: _driverController.driverIdController,
          driverNameController: _driverController.driverNameController,
          onRouteChanged: (route) {
            debugPrint('🔧 Route changed to: $route');
            selectedRoute = route; // Store the selected route locally
          },
          onSave: () {
            debugPrint('🔧 Save button pressed');
            debugPrint('🔧 Selected Route: $selectedRoute');
            debugPrint(
                '🔧 Driver ID: ${_driverController.driverIdController.text.trim()}');
            debugPrint(
                '🔧 Driver Name: ${_driverController.driverNameController.text.trim()}');

            // Save all information in one call
            _driverController.updateDriverInfo(
              route: selectedRoute,
              id: _driverController.driverIdController.text.trim(),
              name: _driverController.driverNameController.text.trim(),
            );
          },
        );
      },
    );
  }

  /// Show route information dialog
  void _showRouteInfoDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return RouteInfoDialog(
          availableRoutes: _driverController.availableRoutes,
          selectedRoute: _driverController.driverData.routeNumber,
          isFormValid: _driverController.isFormValid,
          onShowDriverInfoDialog: () {
            Navigator.of(context).pop();
            _showDriverInfoDialog();
          },
        );
      },
    );
  }

  /// Show settings page
  void _showSettingsPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsPage(),
      ),
    );
  }
}
