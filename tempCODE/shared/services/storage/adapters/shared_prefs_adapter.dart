import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../exceptions/storage_exception.dart';
import 'storage_adapter.dart';

class SharedPrefsAdapter implements StorageAdapter {
  SharedPreferences? _prefs;
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (!_initialized) {
      try {
        _prefs = await SharedPreferences.getInstance();
        _initialized = true;
      } catch (e) {
        throw StorageException(
          'Failed to initialize SharedPreferences',
          originalError: e,
        );
      }
    }
  }

  @override
  Future<bool> containsKey(String key) async {
    await _ensureInitialized();
    return _prefs!.containsKey(key);
  }

  @override
  Future<T?> get<T>(String key) async {
    await _ensureInitialized();
    
    try {
      if (!_prefs!.containsKey(key)) {
        return null;
      }

      // Handle different types
      if (T == String) {
        return _prefs!.getString(key) as T?;
      } else if (T == int) {
        return _prefs!.getInt(key) as T?;
      } else if (T == double) {
        return _prefs!.getDouble(key) as T?;
      } else if (T == bool) {
        return _prefs!.getBool(key) as T?;
      } else if (T == List<String>) {
        return _prefs!.getStringList(key) as T?;
      } else {
        // For complex objects stored as JSON strings
        final String? jsonString = _prefs!.getString(key);
        if (jsonString == null) return null;
        return jsonDecode(jsonString) as T?;
      }
    } catch (e) {
      throw StorageException(
        'Failed to get value for key: $key',
        originalError: e,
      );
    }
  }

  @override
  Future<void> set<T>(String key, T value) async {
    await _ensureInitialized();
    
    try {
      if (value == null) {
        await _prefs!.remove(key);
        return;
      }

      if (value is String) {
        await _prefs!.setString(key, value);
      } else if (value is int) {
        await _prefs!.setInt(key, value);
      } else if (value is double) {
        await _prefs!.setDouble(key, value);
      } else if (value is bool) {
        await _prefs!.setBool(key, value);
      } else if (value is List<String>) {
        await _prefs!.setStringList(key, value);
      } else {
        // For complex objects, store as JSON strings
        final String jsonString = jsonEncode(value);
        await _prefs!.setString(key, jsonString);
      }
    } catch (e) {
      throw StorageException(
        'Failed to set value for key: $key',
        originalError: e,
      );
    }
  }

  @override
  Future<void> remove(String key) async {
    await _ensureInitialized();
    
    try {
      await _prefs!.remove(key);
    } catch (e) {
      throw StorageException(
        'Failed to remove value for key: $key',
        originalError: e,
      );
    }
  }

  @override
  Future<void> clear() async {
    await _ensureInitialized();
    
    try {
      await _prefs!.clear();
    } catch (e) {
      throw StorageException(
        'Failed to clear storage',
        originalError: e,
      );
    }
  }

  @override
  Future<Set<String>> getKeys() async {
    await _ensureInitialized();
    return _prefs!.getKeys();
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
    
    if (_prefs == null) {
      throw StorageException('SharedPreferences not initialized');
    }
  }
}