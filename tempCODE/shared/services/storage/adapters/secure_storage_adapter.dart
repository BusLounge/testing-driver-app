import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../exceptions/storage_exception.dart';
import 'storage_adapter.dart';

class SecureStorageAdapter implements StorageAdapter {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  Set<String>? _cachedKeys;

  @override
  Future<void> init() async {
    // Nothing to initialize for secure storage
    await _cacheKeys();
  }

  @override
  Future<bool> containsKey(String key) async {
    try {
      if (_cachedKeys == null) {
        await _cacheKeys();
      }
      return _cachedKeys!.contains(key);
    } catch (e) {
      throw StorageException(
        'Failed to check if key exists: $key',
        originalError: e,
      );
    }
  }

  @override
  Future<T?> get<T>(String key) async {
    try {
      final value = await _secureStorage.read(key: key);
      if (value == null) return null;

      if (T == String) {
        return value as T;
      } else {
        try {
          return jsonDecode(value) as T;
        } catch (e) {
          // If can't decode as JSON, return as string if T is String
          if (T == String) {
            return value as T;
          }
          rethrow;
        }
      }
    } catch (e) {
      throw StorageException(
        'Failed to get secure value for key: $key',
        originalError: e,
      );
    }
  }

  @override
  Future<void> set<T>(String key, T value) async {
    try {
      if (value == null) {
        await remove(key);
        return;
      }

      String stringValue;
      if (value is String) {
        stringValue = value;
      } else {
        stringValue = jsonEncode(value);
      }

      await _secureStorage.write(key: key, value: stringValue);
      
      // Update cache
      if (_cachedKeys != null) {
        _cachedKeys!.add(key);
      }
    } catch (e) {
      throw StorageException(
        'Failed to set secure value for key: $key',
        originalError: e,
      );
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      await _secureStorage.delete(key: key);
      
      // Update cache
      if (_cachedKeys != null) {
        _cachedKeys!.remove(key);
      }
    } catch (e) {
      throw StorageException(
        'Failed to remove secure value for key: $key',
        originalError: e,
      );
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _secureStorage.deleteAll();
      _cachedKeys = {};
    } catch (e) {
      throw StorageException(
        'Failed to clear secure storage',
        originalError: e,
      );
    }
  }

  @override
  Future<Set<String>> getKeys() async {
    if (_cachedKeys == null) {
      await _cacheKeys();
    }
    return _cachedKeys!;
  }

  Future<void> _cacheKeys() async {
    try {
      final allData = await _secureStorage.readAll();
      _cachedKeys = allData.keys.toSet();
    } catch (e) {
      throw StorageException(
        'Failed to get keys from secure storage',
        originalError: e,
      );
    }
  }
}