import 'package:flutter/material.dart';

class BackgroundServiceCard extends StatelessWidget {
  final bool isRunning;

  const BackgroundServiceCard({
    Key? key,
    required this.isRunning,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!isRunning) return SizedBox.shrink();

    return Card(
      color: Colors.green[50],
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.settings_applications, color: Colors.green, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Background Service Active',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  Text(
                    'Location sharing continues even when app is closed',
                    style: TextStyle(
                      color: Colors.green[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
