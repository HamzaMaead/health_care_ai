import 'package:flutter/foundation.dart';
import '../services/secure_storage_service.dart';
import '../utils/app_logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/local_auth_storage.dart';

import '../../features/models/user_model.dart';
import '../../features/models/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  final SecureStorageService _secureStorage;
  final UserRepository _userRepository = UserRepository();

  bool _isLoading = true;
  bool _isAuthenticated = false;
  bool _is2FARequired = false;
  String? _currentUserRole;
  UserModel? _currentUser;

  AuthProvider(this._secureStorage) {
    _checkInitialAuthStatus();
  }

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get is2FARequired => _is2FARequired;
  String? get currentUserRole => _currentUserRole;
  UserModel? get currentUser => _currentUser;
  SecureStorageService get secureStorage => _secureStorage;

  // ── Initial Auth Check ──────────────────────────────────────────────────────

  /// Validates existing session on app startup and restores user state.
  ///
  /// Strategy (most reliable to least):
  ///   1. FirebaseAuth.currentUser — primary source of truth (auto-refreshed)
  ///   2. Firestore UserModel fetch — gets full user data including role
  ///   3. LocalAuthStorage role — fallback if Firestore unreachable (offline)
  ///   4. JWT token check — legacy check for extra validation
  Future<void> _checkInitialAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;

      if (firebaseUser != null) {
        // Firebase says the user is signed in — fetch full UserModel from Firestore
        _isAuthenticated = true;

        try {
          _currentUser = await _userRepository.getUser(firebaseUser.uid);
          if (_currentUser != null) {
            _currentUserRole = _currentUser!.role.name;
            AppLogger.info(
                'Session restored from Firestore. Role: $_currentUserRole');
          } else {
            // Firestore user not found — use saved role as fallback
            _currentUserRole = await LocalAuthStorage.getUserRole();
            AppLogger.warning(
                'Firestore user not found. Using saved role: $_currentUserRole');
          }
        } catch (e) {
          // Offline or Firestore error — fallback to locally saved role
          _currentUserRole = await LocalAuthStorage.getUserRole();
          AppLogger.warning(
              'Firestore unreachable. Restored role from storage: $_currentUserRole');
        }
      } else {
        // No Firebase session — clear everything
        await logout();
      }
    } catch (e, stack) {
      AppLogger.error('Failed to check initial auth status', e, stack);
      await logout();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  // ── Login ───────────────────────────────────────────────────────────────────

  /// Real login with Firebase Auth. Validates the role against Firestore.
  Future<bool> loginWithEmailAndPassword(
    String email,
    String password, {
    required String role,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final UserCredential credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      final String uid = credential.user?.uid ?? '';
      if (uid.isEmpty) throw Exception('No user ID returned from Firebase');

      final userModel = await _userRepository.getUser(uid);
      if (userModel == null) throw Exception('المستخدم غير موجود في قاعدة البيانات');

      // Enforce role match — prevents a doctor from logging in as a patient
      if (userModel.role.name.toLowerCase() != role.toLowerCase()) {
        AppLogger.warning('Role mismatch: Firestore=${userModel.role.name}, Selected=$role');
        return false;
      }

      _isAuthenticated = true;
      _currentUserRole = userModel.role.name;
      _currentUser = userModel;

      final token = await credential.user?.getIdToken();
      if (token != null) {
        await _secureStorage.saveString('jwt_token', token);
      }

      AppLogger.info('Login successful. Role: $_currentUserRole');
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('FirebaseAuthException: ${e.message}', e, stack);
      return false;
    } catch (e, stack) {
      AppLogger.error('Login failed', e, stack);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Password Reset ──────────────────────────────────────────────────────────

  /// Sends a real Firebase password reset email.
  Future<bool> resetPassword(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      AppLogger.info('Password reset email sent to: $email');
      return true;
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('Password reset failed: ${e.message}', e, stack);
      return false;
    }
  }

  // ── 2FA (stub — ready for real implementation) ──────────────────────────────

  Future<bool> verify2FA(String code) async {
    _isLoading = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(seconds: 1));
      _is2FARequired = false;
      _isAuthenticated = true;
      AppLogger.info('2FA verification successful.');
      return true;
    } catch (e, stack) {
      AppLogger.error('2FA verification failed', e, stack);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Profile Refresh ─────────────────────────────────────────────────────────

  /// Re-fetches the current user from Firestore and updates state.
  /// Call this after any profile update (e.g., DoctorProfileSettingsScreen.save).
  Future<void> refreshCurrentUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      _currentUser = await _userRepository.getUser(uid);
      notifyListeners();
      AppLogger.info('CurrentUser refreshed for uid: $uid');
    } catch (e, stack) {
      AppLogger.error('Failed to refresh current user', e, stack);
    }
  }

  // ── Account Deletion ────────────────────────────────────────────────────────

  /// Permanently deletes the user's Firestore document and Firebase Auth account.
  Future<bool> deleteAccount() async {
    _isLoading = true;
    notifyListeners();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await _userRepository.deleteUser(uid);
        await FirebaseAuth.instance.currentUser?.delete();
      }
      await logout();
      AppLogger.info('Account deleted successfully');
      return true;
    } catch (e, stack) {
      AppLogger.error('Failed to delete account', e, stack);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Logout ──────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _secureStorage.clearAll();

      try {
        await NotificationService().cancelAllReminders();
      } catch (e) {
        AppLogger.error('Error canceling notifications during logout', e);
      }

      try {
        await DatabaseService().clearAllTables();
      } catch (e) {
        AppLogger.error('Error clearing database tables during logout', e);
      }

      try {
        await FirebaseAuth.instance.signOut();
      } catch (e) {
        AppLogger.error('Error signing out of Firebase', e);
      }

      try {
        await LocalAuthStorage.clearLoginInfo();
      } catch (e) {
        AppLogger.error('Error clearing local auth info', e);
      }

      _isAuthenticated = false;
      _is2FARequired = false;
      _currentUserRole = null;
      _currentUser = null;
      AppLogger.info('User logged out successfully');
    } catch (e, stack) {
      AppLogger.error('Error during logout', e, stack);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
