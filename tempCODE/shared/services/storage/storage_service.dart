import 'dart:async';
import 'adapters/shared_prefs_adapter.dart';
import 'exceptions/storage_exception.dart';

class StorageService {
  final SharedPrefsAdapter _adapter = SharedPrefsAdapter();
  bool _initialized = false;
  
  // Cache for frequently accessed values
  final Map<String, dynamic> _cache = {};
  
  // Keys that should be cached
  final Set<String> _cacheableKeys = {};

  // Singleton pattern
  static final StorageService _instance = StorageService._internal();
  
  factory StorageService() {
    return _instance;
  }
  
  StorageService._internal();

  // Initialize the service
  Future<void> init() async {
    if (!_initialized) {
      await _adapter.init();
      _initialized = true;
      
      // Pre-load cacheable keys
      await _loadCacheableItems();
    }
  }

  // Set which keys should be cached in memory
  void setCacheableKeys(Set<String> keys) {
    _cacheableKeys.clear();
    _cacheableKeys.addAll(keys);
  }

  // Check if key exists
  Future<bool> hasKey(String key) async {
    await _ensureInitialized();
    
    // Check cache first
    if (_cache.containsKey(key)) {
      return true;
    }
    
    return _adapter.containsKey(key);
  }

  // Get a string value
  Future<String?> getString(String key) async {
    await _ensureInitialized();
    return _get<String>(key);
  }

  // Get an integer value
  Future<int?> getInt(String key) async {
    await _ensureInitialized();
    return _get<int>(key);
  }

  // Get a double value
  Future<double?> getDouble(String key) async {
    await _ensureInitialized();
    return _get<double>(key);
  }

  // Get a boolean value
  Future<bool?> getBool(String key) async {
    await _ensureInitialized();
    return _get<bool>(key);
  }

  // Get a list of strings
  Future<List<String>?> getStringList(String key) async {
    await _ensureInitialized();
    return _get<List<String>>(key);
  }

  // Get an object value (JSON serializable)
  Future<T?> get<T>(String key) async {
    await _ensureInitialized();
    return _get<T>(key);
  }

  // Generic get implementation
  Future<T?> _get<T>(String key) async {
    // Check cache first
    if (_cache.containsKey(key)) {
      final value = _cache[key];
      if (value == null || value is T) {
        return value as T?;
      }
    }
    
    final value = await _adapter.get<T>(key);
    
    // Cache the value if it's in the cacheable keys
    if (_cacheableKeys.contains(key)) {
      _cache[key] = value;
    }
    
    return value;
  }

  // Save a string value
  Future<void> setString(String key, String value) async {
    await _ensureInitialized();
    await _set(key, value);
  }

  // Save an integer value
  Future<void> setInt(String key, int value) async {
    await _ensureInitialized();
    await _set(key, value);
  }

  // Save a double value
  Future<void> setDouble(String key, double value) async {
    await _ensureInitialized();
    await _set(key, value);
  }

  // Save a boolean value
  Future<void> setBool(String key, bool value) async {
    await _ensureInitialized();
    await _set(key, value);
  }

  // Save a list of strings
  Future<void> setStringList(String key, List<String> value) async {
    await _ensureInitialized();
    await _set(key, value);
  }

  // Save an object value (JSON serializable)
  Future<void> set<T>(String key, T value) async {
    await _ensureInitialized();
    await _set(key, value);
  }

  // Generic set implementation
  Future<void> _set<T>(String key, T value) async {
    await _adapter.set<T>(key, value);
    
    // Update cache if needed
    if (_cacheableKeys.contains(key)) {
      _cache[key] = value;
    } else if (_cache.containsKey(key)) {
      // Remove from cache if it was cached but is no longer cacheable
      _cache.remove(key);
    }
  }

  // Remove a value
  Future<void> remove(String key) async {
    await _ensureInitialized();
    await _adapter.remove(key);
    
    // Remove from cache
    _cache.remove(key);
  }

  // Clear all values
  Future<void> clear() async {
    await _ensureInitialized();
    await _adapter.clear();
    
    // Clear cache
    _cache.clear();
  }

  // Get all keys
  Future<Set<String>> getKeys() async {
    await _ensureInitialized();
    return _adapter.getKeys();
  }

  // Pre-load cacheable items
  Future<void> _loadCacheableItems() async {
    if (_cacheableKeys.isEmpty) return;
    
    for (final key in _cacheableKeys) {
      if (await _adapter.containsKey(key)) {
        _cache[key] = await _adapter.get(key);
      }
    }
  }

  // Ensure the service is initialized
  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }
}