import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/app_logger.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService()
      : _storage = FlutterSecureStorage(
          aOptions: const AndroidOptions(),
          iOptions: IOSOptions(
            accessibility: KeychainAccessibility.first_unlock,
          ),
        );

  /// Saves a string value securely
  Future<void> saveString(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
      AppLogger.info('Saved value for key: $key securely');
    } catch (e, stack) {
      AppLogger.error('Failed to save secure string for key: $key', e, stack);
      rethrow;
    }
  }

  /// Retrieves a string value, returns null if not found
  Future<String?> getString(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e, stack) {
      AppLogger.error('Failed to read secure string for key: $key', e, stack);
      return null;
    }
  }

  /// Deletes a specific key
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
      AppLogger.info('Deleted secure key: $key');
    } catch (e, stack) {
      AppLogger.error('Failed to delete secure key: $key', e, stack);
    }
  }

  /// Clears all secure storage (Useful for logout)
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
      AppLogger.info('Cleared all secure storage');
    } catch (e, stack) {
      AppLogger.error('Failed to clear secure storage', e, stack);
    }
  }
}
