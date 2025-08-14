import 'package:flutter/material.dart';
import '../../features/location/models/location_data.dart';
import 'info_row.dart';

/// A widget to display location information
class LocationInfo extends StatelessWidget {
  /// The location data to display
  final LocationData? locationData;
  
  /// Optional title for the card
  final String? title;
  
  /// Whether to show the heading information
  final bool showHeading;
  
  /// Whether to show the accuracy information
  final bool showAccuracy;
  
  /// Whether to show the speed information
  final bool showSpeed;
  
  /// Whether to show the timestamp information
  final bool showTimestamp;
  
  /// Whether to display as a card
  final bool isCard;
  
  /// Optional color for the card
  final Color? cardColor;

  /// Constructor
  const LocationInfo({
    Key? key,
    required this.locationData,
    this.title,
    this.showHeading = true,
    this.showAccuracy = true,
    this.showSpeed = true,
    this.showTimestamp = false,
    this.isCard = true,
    this.cardColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasLocation = locationData != null;
    
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsets.only(bottom: 8.0, left: 8.0, top: 8.0),
            child: Text(
              title!,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        InfoRow(
          label: 'Coordinates',
          value: hasLocation 
              ? locationData!.formatCoordinates() 
              : 'Not available',
          icon: Icons.location_on,
        ),
        if (showSpeed)
          InfoRow(
            label: 'Speed',
            value: hasLocation && locationData!.speed != null
                ? locationData!.formatSpeed()
                : 'Not available',
            icon: Icons.speed,
          ),
        if (showHeading)
          InfoRow(
            label: 'Heading',
            value: hasLocation && locationData!.heading != null
                ? locationData!.formatHeading()
                : 'Not available',
            icon: Icons.navigation,
          ),
        if (showAccuracy)
          InfoRow(
            label: 'Accuracy',
            value: hasLocation && locationData!.accuracy != null
                ? locationData!.formatAccuracy()
                : 'Not available',
            icon: Icons.gps_fixed,
          ),
        if (showTimestamp && hasLocation)
          InfoRow(
            label: 'Time',
            value: locationData!.timestamp.toLocal().toString().substring(11, 19),
            icon: Icons.access_time,
          ),
      ],
    );

    if (isCard) {
      return Card(
        color: cardColor,
        elevation: 2,
        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: content,
        ),
      );
    }

    return content;
  }
}