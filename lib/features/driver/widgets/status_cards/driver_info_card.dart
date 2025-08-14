import 'package:flutter/material.dart';
import '../../../../shared/widgets/info_row.dart';

class DriverInfoCard extends StatelessWidget {
  final bool isFormValid;
  final String selectedRoute;
  final String driverId;
  final String driverName;
  final VoidCallback onShowDriverInfoDialog;

  const DriverInfoCard({
    Key? key,
    required this.isFormValid,
    required this.selectedRoute,
    required this.driverId,
    required this.driverName,
    required this.onShowDriverInfoDialog,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Driver Information',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: onShowDriverInfoDialog,
                ),
              ],
            ),
            SizedBox(height: 16),
            if (isFormValid) ...[
              InfoRow(
                label: 'Route Number',
                value: selectedRoute,
                icon: Icons.route,
                color: Colors.blue,
              ),
              InfoRow(
                label: 'Driver ID',
                value: driverId,
                icon: Icons.badge,
                color: Colors.green,
              ),
              InfoRow(
                label: 'Driver Name',
                value: driverName,
                icon: Icons.person,
                color: Colors.orange,
              ),
            ] else ...[
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(Icons.assignment_ind,
                        size: 48, color: Colors.grey[400]),
                    SizedBox(height: 8),
                    Text(
                      'Setup Required',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Please select your route and enter driver information to start tracking',
                      style: TextStyle(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: onShowDriverInfoDialog,
                      icon: Icon(Icons.add),
                      label: Text('Setup Driver Info'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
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
