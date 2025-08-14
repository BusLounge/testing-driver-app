import 'package:flutter/material.dart';

class ControlButtons extends StatelessWidget {
  final bool isTracking;
  final bool isFormValid;
  final bool isMqttConnected;
  final VoidCallback onStartTracking;
  final VoidCallback onStopTracking;
  final VoidCallback onConnectMqtt;
  final VoidCallback onShowDriverInfoDialog;

  const ControlButtons({
    Key? key,
    required this.isTracking,
    required this.isFormValid,
    required this.isMqttConnected,
    required this.onStartTracking,
    required this.onStopTracking,
    required this.onConnectMqtt,
    required this.onShowDriverInfoDialog,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main Control Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: (isTracking || !isFormValid) ? null : onStartTracking,
              icon: Icon(Icons.play_arrow),
              label: Text('Start Tracking'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: Size(140, 50),
                elevation: 4,
              ),
            ),
            ElevatedButton.icon(
              onPressed: isTracking ? onStopTracking : null,
              icon: Icon(Icons.stop),
              label: Text('Stop Tracking'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: Size(140, 50),
                elevation: 4,
              ),
            ),
          ],
        ),

        SizedBox(height: 20),

        // Additional Actions
        if (!isMqttConnected && isFormValid)
          ElevatedButton.icon(
            onPressed: onConnectMqtt,
            icon: Icon(Icons.refresh),
            label: Text('Connect to Server'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              minimumSize: Size(200, 50),
              elevation: 4,
            ),
          ),

        if (!isFormValid)
          ElevatedButton.icon(
            onPressed: onShowDriverInfoDialog,
            icon: Icon(Icons.settings),
            label: Text('Setup Driver Information'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              minimumSize: Size(200, 50),
              elevation: 4,
            ),
          ),
      ],
    );
  }
}
