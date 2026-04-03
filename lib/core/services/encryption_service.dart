import 'package:encrypt/encrypt.dart';
import '../utils/app_logger.dart';
import 'secure_storage_service.dart';

class EncryptionService {
  static late Key _key;
  static late Encrypter _encrypter;
  static bool _isInitialized = false;

  /// Initializes the encryption service by securely generating or retrieving the global AES key
  static Future<void> initialize(SecureStorageService storage) async {
    if (_isInitialized) return;
    const keyName = 'aes_master_key';
    
    try {
      String? storedKey = await storage.getString(keyName);
      if (storedKey == null) {
        final newKey = Key.fromSecureRandom(32).base64;
        await storage.saveString(keyName, newKey);
        _key = Key.fromBase64(newKey);
        AppLogger.info('AES Master Key generated and stored.');
      } else {
        _key = Key.fromBase64(storedKey);
        AppLogger.info('AES Master Key loaded from secure storage.');
      }
      
      _encrypter = Encrypter(AES(_key, mode: AESMode.gcm));
      _isInitialized = true;
    } catch (e, stack) {
      AppLogger.error('Failed to initialize EncryptionService', e, stack);
      // Fallback for extreme errors. Should not normally be reached.
      _key = Key.fromUtf8('fallback32lengthsupersecretkey1!');
      _encrypter = Encrypter(AES(_key, mode: AESMode.gcm));
      _isInitialized = true;
    }
  }

  /// Encrypts a plain text string using AES-GCM
  static String encryptData(String plainText) {
    if (!_isInitialized) throw Exception('EncryptionService is not initialized');
    try {
      // GCM Mode requires a unique IV for each encryption to prevent cryptographic attacks
      final iv = IV.fromSecureRandom(16);
      final encrypted = _encrypter.encrypt(plainText, iv: iv);
      // We append the base64 IV to the encrypted text so it can be extracted during decryption
      return '${iv.base64}:${encrypted.base64}';
    } catch (e, stack) {
      AppLogger.error('Encryption failed', e, stack);
      throw Exception('Failed to encrypt data');
    }
  }

  /// Decrypts an AES-GCM encrypted string with the appended IV
  static String decryptData(String encryptedString) {
    if (!_isInitialized) throw Exception('EncryptionService is not initialized');
    try {
      final parts = encryptedString.split(':');
      if (parts.length != 2) throw Exception('Invalid encrypted format');

      final extractedIv = IV.fromBase64(parts[0]);
      final encryptedData = Encrypted.fromBase64(parts[1]);

      return _encrypter.decrypt(encryptedData, iv: extractedIv);
    } catch (e, stack) {
      AppLogger.error('Decryption failed', e, stack);
      throw Exception('Failed to decrypt data');
    }
  }
}
