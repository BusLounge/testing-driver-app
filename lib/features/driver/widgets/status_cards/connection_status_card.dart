import 'package:flutter/material.dart';

class ConnectionStatusCard extends StatelessWidget {
  final bool isConnected;
  final bool isBackgroundServiceRunning;
  final String statusMessage;

  const ConnectionStatusCard({
    Key? key,
    required this.isConnected,
    required this.isBackgroundServiceRunning,
    required this.statusMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isConnected ? Colors.green[100] : Colors.red[100],
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isConnected ? Icons.cloud_done : Icons.cloud_off,
                  color: isConnected ? Colors.green : Colors.red,
                  size: 32,
                ),
                SizedBox(width: 8),
                Text(
                  isConnected ? 'Connected' : 'Disconnected',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isConnected ? Colors.green : Colors.red,
                  ),
                ),
                if (isBackgroundServiceRunning) ...[
                  SizedBox(width: 8),
                  Icon(Icons.work_outline, color: Colors.green, size: 20),
                ],
              ],
            ),
            SizedBox(height: 8),
            Text(
              statusMessage,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (isBackgroundServiceRunning) ...[
              SizedBox(height: 8),
              Text(
                'Background service ensures continuous location sharing',
                style: TextStyle(
                  color: Colors.green[600],
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
