import 'package:flutter/material.dart';

class RouteStatusCard extends StatelessWidget {
  final String selectedRoute;
  final bool isTracking;

  const RouteStatusCard({
    Key? key,
    required this.selectedRoute,
    required this.isTracking,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (selectedRoute.isEmpty) return SizedBox.shrink();

    return Card(
      color: Colors.blue[50],
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.route, color: Colors.blue, size: 32),
                SizedBox(width: 8),
                Text(
                  'Route $selectedRoute',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              isTracking
                  ? 'Now broadcasting your location to passengers'
                  : 'Ready to start broadcasting your location',
              style: TextStyle(color: Colors.blue[600]),
              textAlign: TextAlign.center,
            ),
            if (isTracking) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.radio_button_checked,
                        color: Colors.green, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.green[800],
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
