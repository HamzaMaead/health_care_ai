import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import '../utils/app_logger.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Checks if the device supports any biometric authentication.
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canAuthenticate;
    } on PlatformException catch (e) {
      AppLogger.error('Error checking biometric availability', e);
      return false;
    }
  }

  /// Lists available biometric types (e.g., face, fingerprint).
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      AppLogger.error('Error getting available biometrics', e);
      return <BiometricType>[];
    }
  }

  /// Attempts to authenticate the user using biometrics.
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Allows PIN/Pattern fallback if biometrics fail
          useErrorDialogs: true,
        ),
      );
    } on PlatformException catch (e) {
      AppLogger.error('Biometric authentication error', e);
      return false;
    }
  }
}
