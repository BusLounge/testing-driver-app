import 'package:flutter/material.dart';

class DriverInfoDialog extends StatefulWidget {
  final String selectedRoute;
  final String driverId;
  final String driverName;
  final List<String> availableRoutes;
  final TextEditingController driverIdController;
  final TextEditingController driverNameController;
  final Function(String route) onRouteChanged;
  final VoidCallback onSave;

  const DriverInfoDialog({
    Key? key,
    required this.selectedRoute,
    required this.driverId,
    required this.driverName,
    required this.availableRoutes,
    required this.driverIdController,
    required this.driverNameController,
    required this.onRouteChanged,
    required this.onSave,
  }) : super(key: key);

  @override
  State<DriverInfoDialog> createState() => _DriverInfoDialogState();
}

class _DriverInfoDialogState extends State<DriverInfoDialog> {
  late String _selectedRoute;

  @override
  void initState() {
    super.initState();
    _selectedRoute = widget.selectedRoute;
    // Pre-fill controllers with current values
    widget.driverIdController.text = widget.driverId;
    widget.driverNameController.text = widget.driverName;
  }

  bool get _isFormValid {
    return _selectedRoute.isNotEmpty &&
        widget.driverIdController.text.trim().isNotEmpty &&
        widget.driverNameController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.person, color: Colors.blue),
          SizedBox(width: 8),
          Text('Driver Information'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Enter your details to start tracking passengers on your route',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),

            // Route Selection Dropdown
            DropdownButtonFormField<String>(
              value: _selectedRoute.isEmpty ? null : _selectedRoute,
              decoration: InputDecoration(
                labelText: 'Select Your Route *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.route),
                helperText: 'Choose the route you are driving',
              ),
              items: widget.availableRoutes.map((String route) {
                return DropdownMenuItem<String>(
                  value: route,
                  child: Text('Route $route'),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedRoute = newValue ?? "";
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a route';
                }
                return null;
              },
            ),
            SizedBox(height: 16),

            // Driver ID Field
            TextField(
              controller: widget.driverIdController,
              decoration: InputDecoration(
                labelText: 'Driver ID *',
                hintText: 'e.g., DRV001, D123',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
                helperText: 'Your unique driver identification',
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            SizedBox(height: 16),

            // Driver Name Field
            TextField(
              controller: widget.driverNameController,
              decoration: InputDecoration(
                labelText: 'Driver Name *',
                hintText: 'e.g., John Silva',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
                helperText: 'Your full name for passenger identification',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: 16),

            // Info card
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This information will be visible to passengers tracking your route',
                      style: TextStyle(
                        color: Colors.blue[800],
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_isFormValid) {
              widget.onRouteChanged(_selectedRoute);
              widget.onSave();
              Navigator.of(context).pop();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Please fill all required fields'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: Text('Save & Continue'),
        ),
      ],
    );
  }
}
