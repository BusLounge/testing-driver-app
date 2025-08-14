import 'package:flutter/material.dart';

class RouteInfoDialog extends StatelessWidget {
  final List<String> availableRoutes;
  final String selectedRoute;
  final bool isFormValid;
  final VoidCallback onShowDriverInfoDialog;

  const RouteInfoDialog({
    Key? key,
    required this.availableRoutes,
    required this.selectedRoute,
    required this.isFormValid,
    required this.onShowDriverInfoDialog,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue),
          SizedBox(width: 8),
          Text('Route Information'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Routes:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          ...availableRoutes
              .map((route) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Icon(Icons.route, size: 16, color: Colors.grey[600]),
                        SizedBox(width: 8),
                        Text('Route $route'),
                        if (route == selectedRoute) ...[
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'SELECTED',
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
                  ))
              .toList(),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.amber[800]),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Select the route you are currently driving to help passengers find you',
                    style: TextStyle(
                      color: Colors.amber[800],
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Close'),
        ),
        if (!isFormValid)
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onShowDriverInfoDialog();
            },
            child: Text('Select Route'),
          ),
      ],
    );
  }
}
