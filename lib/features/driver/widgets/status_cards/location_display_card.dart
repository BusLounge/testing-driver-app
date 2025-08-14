import 'package:flutter/material.dart';
import '../../../../features/location/models/location_data.dart'
    as app_location;

class LocationDisplayCard extends StatelessWidget {
  final app_location.LocationData? currentLocation;

  const LocationDisplayCard({
    Key? key,
    required this.currentLocation,
  }) : super(key: key);

  Widget _buildLocationInfo(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentLocation == null) return SizedBox.shrink();

    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Current Location',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLocationInfo(
                  'Latitude',
                  '${currentLocation!.latitude.toStringAsFixed(6)}',
                ),
                _buildLocationInfo(
                  'Longitude',
                  '${currentLocation!.longitude.toStringAsFixed(6)}',
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLocationInfo(
                  'Speed',
                  '${((currentLocation!.speed ?? 0) * 3.6).toStringAsFixed(1)} km/h',
                ),
                _buildLocationInfo(
                  'Accuracy',
                  '${(currentLocation!.accuracy ?? 0).toStringAsFixed(1)} m',
                ),
              ],
            ),
            if (currentLocation!.heading != null) ...[
              SizedBox(height: 16),
              _buildLocationInfo(
                'Heading',
                '${currentLocation!.heading!.toStringAsFixed(1)}°',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
