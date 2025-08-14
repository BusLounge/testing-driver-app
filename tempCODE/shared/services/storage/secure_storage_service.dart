import 'adapters/secure_storage_adapter.dart';
import 'exceptions/storage_exception.dart';

class SecureStorageService {
  final SecureStorageAdapter _adapter = SecureStorageAdapter();
  bool _initialized = false;

  // Singleton pattern
  static final SecureStorageService _instance = SecureStorageService._internal();
  
  factory SecureStorageService() {
    return _instance;
  }
  
  SecureStorageService._internal();

  // Initialize the service
  Future<void> init() async {
    if (!_initialized) {
      await _adapter.init();
      _initialized = true;
    }
  }

  // Check if key exists
  Future<bool> hasKey(String key) async {
    await _ensureInitialized();
    return _adapter.containsKey(key);
  }

  // Get a string value
  Future<String?> getString(String key) async {
    await _ensureInitialized();
    return _adapter.get<String>(key);
  }

  // Get an object value
  Future<T?> get<T>(String key) async {
    await _ensureInitialized();
    return _adapter.get<T>(key);
  }

  // Save a string value
  Future<void> setString(String key, String value) async {
    await _ensureInitialized();
    await _adapter.set<String>(key, value);
  }

  // Save an object value
  Future<void> set<T>(String key, T value) async {
    await _ensureInitialized();
    await _adapter.set<T>(key, value);
  }

  // Remove a value
  Future<void> remove(String key) async {
    await _ensureInitialized();
    await _adapter.remove(key);
  }

  // Clear all values
  Future<void> clear() async {
    await _ensureInitialized();
    await _adapter.clear();
  }

  // Get all keys
  Future<Set<String>> getKeys() async {
    await _ensureInitialized();
    return _adapter.getKeys();
  }

  // Ensure the service is initialized
  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }
}