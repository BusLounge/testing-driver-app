// Example usage in your application
import 'package:flutter/material.dart';
import '../../../shared/services/server_config/server_config_manager.dart';
import '../../../shared/services/server_config/models/server_config.dart';

class ServerConfigScreen extends StatefulWidget {
  @override
  _ServerConfigScreenState createState() => _ServerConfigScreenState();
}

class _ServerConfigScreenState extends State<ServerConfigScreen> {
  final ServerConfigManager _configManager = ServerConfigManager();
  List<ServerConfig> _configs = [];
  ServerConfig? _activeConfig;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfigurations();
  }

  Future<void> _loadConfigurations() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Make sure manager is initialized
      await _configManager.init();
      
      // Get available configurations
      final configs = await _configManager.getAvailableConfigs();
      
      setState(() {
        _configs = configs;
        _activeConfig = _configManager.activeConfig;
        _isLoading = false;
      });
    } catch (e) {
      // Handle error
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _setActiveConfig(String configId) async {
    try {
      await _configManager.setActiveConfig(configId);
      setState(() {
        _activeConfig = _configManager.activeConfig;
      });
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server configuration changed')),
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Server Configuration'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _configs.length,
              itemBuilder: (context, index) {
                final config = _configs[index];
                final isActive = _activeConfig?.id == config.id;
                
                return ListTile(
                  title: Text(config.name),
                  subtitle: Text('${config.apiUrl}\n${config.mqttHost}:${config.mqttPort}'),
                  trailing: isActive
                      ? Icon(Icons.check_circle, color: Colors.green)
                      : TextButton(
                          child: Text('Activate'),
                          onPressed: () => _setActiveConfig(config.id),
                        ),
                  isThreeLine: true,
                );
              },
            ),
    );
  }
}