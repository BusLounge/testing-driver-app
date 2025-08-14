import 'package:flutter/material.dart';
import '../widgets/server_config_widget.dart';
import '../../../services/mqtt/mqtt_service.dart';

/// Settings screen for driver app configuration
class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final MqttService _mqttService = MqttService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Connection Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          _mqttService.isConnected
                              ? Icons.wifi
                              : Icons.wifi_off,
                          color: _mqttService.isConnected
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _mqttService.isConnected
                              ? 'Connected to ${_mqttService.currentServerConfig.host}'
                              : 'Disconnected',
                          style: TextStyle(
                            color: _mqttService.isConnected
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (_mqttService.isConnected) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Route: ${_mqttService.routeNumber}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      Text(
                        'Driver: ${_mqttService.driverName} (${_mqttService.driverId})',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Server Configuration Widget
            ServerConfigWidget(
              onConfigurationChanged: () {
                // Refresh the connection status when config changes
                setState(() {});
              },
            ),

            const SizedBox(height: 16),

            // Driver Information Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Driver Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Route Number', _mqttService.routeNumber),
                    _buildInfoRow('Driver ID', _mqttService.driverId),
                    _buildInfoRow('Driver Name', _mqttService.driverName),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Help Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.help_outline, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'Server Configuration Help',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Server Host: IP address or domain name of the MQTT server\n'
                      '• MQTT Port: Port number for MQTT communication (default: 1883)\n'
                      '• API URL: Optional HTTP API endpoint for additional services\n'
                      '• Use "Test" to verify connection before saving\n'
                      '• Changes will automatically reconnect the MQTT client',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.info_outline,
                            size: 16, color: Colors.orange),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Default server: ${_mqttService.currentServerConfig.host}:${_mqttService.currentServerConfig.port}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not set' : value,
              style: TextStyle(
                color: value.isEmpty ? Colors.grey : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
