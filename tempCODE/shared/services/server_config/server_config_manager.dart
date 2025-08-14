import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../storage/storage_service.dart';
import '../storage/secure_storage_service.dart';
import 'models/server_config.dart';
import 'exceptions/server_config_exception.dart';

class ServerConfigManager {
  // Dependencies
  final StorageService _storageService = StorageService();
  final SecureStorageService _secureStorage = SecureStorageService();
  
  // Storage keys
  static const String _activeConfigIdKey = 'active_server_config_id';
  static const String _configListKey = 'server_configs_list';
  static const String _configPrefix = 'server_config_';
  
  // Stream controller for config changes
  final StreamController<ServerConfig> _configChangeController = 
      StreamController<ServerConfig>.broadcast();
  
  // Current active config
  ServerConfig? _activeConfig;
  List<ServerConfig>? _availableConfigs;
  
  // Default configurations
  final List<ServerConfig> _defaultConfigs = [
    ServerConfig(
      id: 'dev',
      name: 'Development',
      apiUrl: 'http://dev-api.example.com',
      mqttHost: 'dev-mqtt.example.com',
      mqttPort: 1883,
      environment: ServerEnvironment.development,
    ),
    ServerConfig(
      id: 'staging',
      name: 'Staging',
      apiUrl: 'https://staging-api.example.com',
      mqttHost: 'staging-mqtt.example.com',
      mqttPort: 8883,
      useTls: true,
      environment: ServerEnvironment.staging,
    ),
    ServerConfig(
      id: 'prod',
      name: 'Production',
      apiUrl: 'https://api.example.com',
      mqttHost: 'mqtt.example.com',
      mqttPort: 8883,
      useTls: true,
      environment: ServerEnvironment.production,
    ),
  ];
  
  // Singleton instance
  static final ServerConfigManager _instance = ServerConfigManager._internal();
  
  // Factory constructor
  factory ServerConfigManager() {
    return _instance;
  }
  
  // Private constructor
  ServerConfigManager._internal();
  
  // Initialize the manager
  Future<void> init() async {
    await _storageService.init();
    await _secureStorage.init();
    
    // Set cacheable keys for performance
    _storageService.setCacheableKeys({_activeConfigIdKey});
    
    // Load configs and set active config
    await _loadConfigs();
  }
  
  // Get active server config
  ServerConfig get activeConfig {
    if (_activeConfig == null) {
      throw ServerConfigException('No active server configuration. Call init() first.');
    }
    return _activeConfig!;
  }
  
  // Get stream of config changes
  Stream<ServerConfig> get configChanges => _configChangeController.stream;
  
  // Get all available configurations
  Future<List<ServerConfig>> getAvailableConfigs() async {
    if (_availableConfigs == null) {
      await _loadConfigs();
    }
    return _availableConfigs!;
  }
  
  // Set active configuration by ID
  Future<void> setActiveConfig(String configId) async {
    // Load configs if not loaded
    if (_availableConfigs == null) {
      await _loadConfigs();
    }
    
    // Find config by ID
    final config = _availableConfigs!.firstWhere(
      (config) => config.id == configId,
      orElse: () => throw ServerConfigException('Configuration not found: $configId'),
    );
    
    // Save active config ID
    await _storageService.setString(_activeConfigIdKey, configId);
    
    // Set active config
    _activeConfig = config;
    
    // Notify listeners
    _configChangeController.add(config);
  }
  
  // Add or update a configuration
  Future<void> saveConfig(ServerConfig config) async {
    // Load configs if not loaded
    if (_availableConfigs == null) {
      await _loadConfigs();
    }
    
    // Check if config already exists
    final existingIndex = _availableConfigs!.indexWhere((c) => c.id == config.id);
    
    if (existingIndex >= 0) {
      // Update existing config
      _availableConfigs![existingIndex] = config;
    } else {
      // Add new config
      _availableConfigs!.add(config);
    }
    
    // Save to storage
    await _saveConfigs();
    
    // Update active config if it's the current one
    if (_activeConfig != null && _activeConfig!.id == config.id) {
      _activeConfig = config;
      _configChangeController.add(config);
    }
  }
  
  // Delete a configuration
  Future<void> deleteConfig(String configId) async {
    // Load configs if not loaded
    if (_availableConfigs == null) {
      await _loadConfigs();
    }
    
    // Check if trying to delete active config
    if (_activeConfig != null && _activeConfig!.id == configId) {
      throw ServerConfigException(
        'Cannot delete active configuration. Set a different active configuration first.',
      );
    }
    
    // Remove config
    _availableConfigs!.removeWhere((c) => c.id == configId);
    
    // Save to storage
    await _saveConfigs();
  }
  
  // Reset to default configurations
  Future<void> resetToDefaults() async {
    _availableConfigs = List.from(_defaultConfigs);
    
    // Set default active config
    final defaultActiveConfig = _defaultConfigs.first;
    _activeConfig = defaultActiveConfig;
    
    // Save to storage
    await _saveConfigs();
    await _storageService.setString(_activeConfigIdKey, defaultActiveConfig.id);
    
    // Notify listeners
    _configChangeController.add(defaultActiveConfig);
  }
  
  // Load configurations from storage
  Future<void> _loadConfigs() async {
    try {
      // Get config list
      final configsJson = await _storageService.getString(_configListKey);
      
      if (configsJson != null) {
        final List<dynamic> configsList = jsonDecode(configsJson);
        _availableConfigs = configsList
            .map((json) => ServerConfig.fromMap(json))
            .toList();
      } else {
        // Use default configs if none stored
        _availableConfigs = List.from(_defaultConfigs);
        await _saveConfigs();
      }
      
      // Get active config ID
      final activeConfigId = await _storageService.getString(_activeConfigIdKey);
      
      if (activeConfigId != null) {
        // Find active config
        final config = _availableConfigs!.firstWhere(
          (config) => config.id == activeConfigId,
          orElse: () => _availableConfigs!.first,
        );
        
        _activeConfig = config;
      } else {
        // Use first config as active if none set
        _activeConfig = _availableConfigs!.first;
        await _storageService.setString(_activeConfigIdKey, _activeConfig!.id);
      }
      
      // Load secure config data like passwords
      await _loadSecureConfigData();
    } catch (e) {
      debugPrint('Error loading configurations: ${e.toString()}');
      
      // Use default configs on error
      _availableConfigs = List.from(_defaultConfigs);
      _activeConfig = _availableConfigs!.first;
      
      // Save defaults
      await _saveConfigs();
      await _storageService.setString(_activeConfigIdKey, _activeConfig!.id);
    }
  }
  
  // Save configurations to storage
  Future<void> _saveConfigs() async {
    try {
      // Remove sensitive data before saving
      final configsToSave = _availableConfigs!.map((config) {
        // Create a copy without password
        return config.copyWith(password: null);
      }).toList();
      
      // Save config list
      final configsJson = jsonEncode(configsToSave.map((c) => c.toMap()).toList());
      await _storageService.setString(_configListKey, configsJson);
      
      // Save secure data separately
      await _saveSecureConfigData();
    } catch (e) {
      throw ServerConfigException(
        'Failed to save configurations: ${e.toString()}',
      );
    }
  }
  
  // Load secure data like passwords
  Future<void> _loadSecureConfigData() async {
    if (_availableConfigs == null) return;
    
    for (int i = 0; i < _availableConfigs!.length; i++) {
      final config = _availableConfigs![i];
      final secureKey = _getSecureKey(config.id);
      
      final secureData = await _secureStorage.getString(secureKey);
      if (secureData != null) {
        final Map<String, dynamic> data = jsonDecode(secureData);
        
        // Update config with secure data
        _availableConfigs![i] = config.copyWith(
          password: data['password'],
        );
        
        // Update active config if needed
        if (_activeConfig != null && _activeConfig!.id == config.id) {
          _activeConfig = _availableConfigs![i];
        }
      }
    }
  }
  
  // Save secure data like passwords
  Future<void> _saveSecureConfigData() async {
    if (_availableConfigs == null) return;
    
    for (final config in _availableConfigs!) {
      if (config.password != null) {
        final secureKey = _getSecureKey(config.id);
        final secureData = jsonEncode({
          'password': config.password,
        });
        
        await _secureStorage.setString(secureKey, secureData);
      }
    }
  }
  
  // Get secure storage key for a config
  String _getSecureKey(String configId) {
    return '${_configPrefix}${configId}_secure';
  }
  
  // Dispose resources
  void dispose() {
    _configChangeController.close();
  }
}