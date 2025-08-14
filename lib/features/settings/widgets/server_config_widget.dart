import 'package:flutter/material.dart';
import '../../../services/config/server_config_service.dart';

/// Widget for server configuration controls (similar to passenger app)
class ServerConfigWidget extends StatefulWidget {
  final VoidCallback? onConfigurationChanged;

  const ServerConfigWidget({
    Key? key,
    this.onConfigurationChanged,
  }) : super(key: key);

  @override
  State<ServerConfigWidget> createState() => _ServerConfigWidgetState();
}

class _ServerConfigWidgetState extends State<ServerConfigWidget> {
  final ServerConfigService _configService = ServerConfigService();
  final _hostController = TextEditingController();
  final _portController = TextEditingController();
  final _apiUrlController = TextEditingController();

  bool _isLoading = false;
  bool _isTestingConnection = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCurrentConfiguration();
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _apiUrlController.dispose();
    super.dispose();
  }

  void _loadCurrentConfiguration() {
    final config = _configService.currentConfig;
    _hostController.text = config.host;
    _portController.text = config.port.toString();
    _apiUrlController.text = config.apiUrl;
  }

  Future<void> _updateConfiguration() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final host = _hostController.text.trim();
      final portText = _portController.text.trim();
      final apiUrl = _apiUrlController.text.trim();

      if (host.isEmpty) {
        throw Exception('Host cannot be empty');
      }

      final port = int.tryParse(portText);
      if (port == null) {
        throw Exception('Port must be a valid number');
      }

      final success = await _configService.updateServerConfig(
        host: host,
        port: port,
        apiUrl: apiUrl.isNotEmpty ? apiUrl : null,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Server configuration updated successfully'),
            backgroundColor: Colors.green,
          ),
        );

        if (widget.onConfigurationChanged != null) {
          widget.onConfigurationChanged!();
        }
      } else {
        throw Exception('Failed to update server configuration');
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testConnection() async {
    if (_isTestingConnection) return;

    setState(() {
      _isTestingConnection = true;
      _errorMessage = null;
    });

    try {
      // First update configuration
      await _updateConfiguration();

      if (_errorMessage != null) return;

      // Then test connection
      final success = await _configService.testConnection();

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Connection test successful'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Connection test failed');
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            'Connection test failed: ${e.toString().replaceFirst('Exception: ', '')}';
      });
    } finally {
      setState(() {
        _isTestingConnection = false;
      });
    }
  }

  Future<void> _showPredefinedServers() async {
    final predefinedServers = _configService.getPredefinedServers();

    final selected = await showDialog<ServerConfig>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Server'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: predefinedServers.length,
            itemBuilder: (context, index) {
              final server = predefinedServers[index];
              return ListTile(
                title: Text(server.name ?? server.host),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${server.host}:${server.port}'),
                    if (server.description != null)
                      Text(
                        server.description!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
                onTap: () => Navigator.of(context).pop(server),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selected != null) {
      _hostController.text = selected.host;
      _portController.text = selected.port.toString();
      _apiUrlController.text = selected.apiUrl;
      await _updateConfiguration();
    }
  }

  Future<void> _resetToDefault() async {
    await _configService.resetToDefault();
    _loadCurrentConfiguration();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Reset to default configuration'),
        backgroundColor: Colors.blue,
      ),
    );

    if (widget.onConfigurationChanged != null) {
      widget.onConfigurationChanged!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title and actions
            Row(
              children: [
                const Text(
                  'Server Configuration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    switch (value) {
                      case 'predefined':
                        _showPredefinedServers();
                        break;
                      case 'reset':
                        _resetToDefault();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'predefined',
                      child: Row(
                        children: [
                          Icon(Icons.list),
                          SizedBox(width: 8),
                          Text('Predefined Servers'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'reset',
                      child: Row(
                        children: [
                          Icon(Icons.refresh),
                          SizedBox(width: 8),
                          Text('Reset to Default'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Error message display
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  border: Border.all(color: Colors.red[200]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red[600], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ),
                  ],
                ),
              ),

            // Server host input
            TextField(
              controller: _hostController,
              decoration: const InputDecoration(
                labelText: 'Server Host',
                hintText: '15.206.195.178 or mqtt.example.com',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.dns),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),

            // Server port input
            TextField(
              controller: _portController,
              decoration: const InputDecoration(
                labelText: 'MQTT Port',
                hintText: '1883',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.settings_ethernet),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),

            // API URL input (optional)
            TextField(
              controller: _apiUrlController,
              decoration: const InputDecoration(
                labelText: 'API URL (Optional)',
                hintText: 'http://15.206.195.178:8080',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _updateConfiguration,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(_isLoading ? 'Saving...' : 'Save'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isTestingConnection ? null : _testConnection,
                    icon: _isTestingConnection
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_find),
                    label: Text(_isTestingConnection ? 'Testing...' : 'Test'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
