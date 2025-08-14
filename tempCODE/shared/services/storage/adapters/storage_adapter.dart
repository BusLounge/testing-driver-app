abstract class StorageAdapter {
  /// Initialize the storage
  Future<void> init();

  /// Check if a key exists
  Future<bool> containsKey(String key);

  /// Get a value by key
  Future<T?> get<T>(String key);

  /// Set a value by key
  Future<void> set<T>(String key, T value);

  /// Remove a value by key
  Future<void> remove(String key);

  /// Clear all values
  Future<void> clear();

  /// Get all keys
  Future<Set<String>> getKeys();
}