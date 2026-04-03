import 'package:jwt_decoder/jwt_decoder.dart';
import '../utils/app_logger.dart';

class TokenManager {
  /// Checks if a JWT token is expired
  static bool isTokenExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      AppLogger.warning('Invalid token format during expiration check');
      return true; // Treat invalid tokens as expired
    }
  }

  /// Extracts the expiration date from a token
  static DateTime? getTokenExpirationDate(String token) {
    try {
      return JwtDecoder.getExpirationDate(token);
    } catch (e) {
      AppLogger.warning('Could not extract expiration date from token');
      return null;
    }
  }

  /// Extracts user role (Doctor or Patient) from the JWT payload
  static String? getUserRole(String token) {
    try {
      final Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      // Assumes the role is stored under a 'role' key in the payload.
      return decodedToken['role'] as String?;
    } catch (e) {
      AppLogger.error('Failed to decode token for role', e);
      return null;
    }
  }

  /// Extracts the user ID from the JWT payload
  static String? getUserId(String token) {
    try {
      final Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      return decodedToken['sub'] as String? ?? decodedToken['id'] as String?;
    } catch (e) {
      AppLogger.error('Failed to decode token for user ID', e);
      return null;
    }
  }
}
