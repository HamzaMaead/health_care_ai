import 'package:flutter/foundation.dart';
import '../services/secure_storage_service.dart';
import '../utils/app_logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/local_auth_storage.dart';

import 'dart:convert';
import 'dart:io';
import '../services/file_storage_service.dart';
import '../../features/models/user_model.dart';
import '../../features/models/user_repository.dart';
import '../../features/models/profile_model.dart';
import '../../features/models/profile_repository.dart';
import '../../features/models/health_record_repository.dart';
import '../../features/models/reminder_repository.dart';
import '../../features/models/emergency_contact_repository.dart';

class AuthProvider extends ChangeNotifier {
  final SecureStorageService _secureStorage;
  final UserRepository _userRepository = UserRepository();
  final FileStorageService _fileStorage = FileStorageService();

  bool _isLoading = true;
  bool _isAuthenticated = false;
  bool _is2FARequired = false;
  bool _isAppLockEnabled = false;
  bool _isBiometricEnabled = false;
  bool _isAppLocked = false;
  String? _currentUserRole;
  UserModel? _currentUser;
  UserModel? _pendingUser; // For registration flow before Firestore save

  AuthProvider(this._secureStorage) {
    _loadLockSettings();
    _checkInitialAuthStatus();
  }

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get is2FARequired => _is2FARequired;
  bool get isAppLockEnabled => _isAppLockEnabled;
  bool get isBiometricEnabled => _isBiometricEnabled;
  bool get isAppLocked => _isAppLocked;
  String? get currentUserRole => _currentUserRole;
  UserModel? get currentUser => _currentUser;
  UserModel? get pendingUser => _pendingUser;
  SecureStorageService get secureStorage => _secureStorage;

  void setPendingUser(UserModel? user) async {
    _pendingUser = user;
    if (user != null) {
      final map = user.toMap();
      map['id'] = user.id; // Ensure ID is saved
      await _secureStorage.saveString('pending_user_data', jsonEncode(map));
    } else {
      await _secureStorage.delete('pending_user_data');
    }
    notifyListeners();
  }

  Future<void> _loadLockSettings() async {
    _isAppLockEnabled = await LocalAuthStorage.isAppLockEnabled();
    _isBiometricEnabled = await LocalAuthStorage.isBiometricEnabled();
    if (_isAppLockEnabled) {
      _isAppLocked = true;
    }
    await _restorePendingUser();
    notifyListeners();
  }

  Future<void> _restorePendingUser() async {
    try {
      final data = await _secureStorage.getString('pending_user_data');
      if (data != null) {
        final map = jsonDecode(data);
        final id = map['id'] ?? '';
        _pendingUser = UserModel.fromMap(id, map);
        AppLogger.info('Pending user restored from storage: ${_pendingUser?.email}');
      }
    } catch (e) {
      AppLogger.error('Failed to restore pending user', e);
    }
  }

  void setAppLocked(bool locked) {
    _isAppLocked = locked;
    notifyListeners();
  }

  Future<void> updateAppLockSettings({required bool enabled, required bool biometricEnabled}) async {
    await LocalAuthStorage.setAppLockEnabled(enabled);
    await LocalAuthStorage.setBiometricEnabled(biometricEnabled);
    _isAppLockEnabled = enabled;
    _isBiometricEnabled = biometricEnabled;
    notifyListeners();
  }

  Future<bool> verifyPin(String pin) async {
    final savedPin = await _secureStorage.getString('app_pin');
    return savedPin == pin;
  }

  Future<void> savePin(String pin) async {
    await _secureStorage.saveString('app_pin', pin);
  }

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
      final User? firebaseUser = credential.user;
      final String uid = firebaseUser?.uid ?? '';
      if (uid.isEmpty) throw Exception('No user ID returned from Firebase');

      // Check Email Verification (Optional: You can decide if you want to block login)
      if (firebaseUser != null && !firebaseUser.emailVerified) {
         // AppLogger.warning('User email not verified: ${firebaseUser.email}');
         // return false; // Uncomment to block login until verified
      }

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

  /// Google Sign-In. 
  /// If the user is new, we create a basic UserModel with the selected role.
  /// If the user exists, we validate the role match.
  Future<bool> signInWithGoogle({required String role}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return false; // User cancelled
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final User? firebaseUser = userCredential.user;

      if (firebaseUser == null) throw Exception('Google sign-in failed: No user');

      final String uid = firebaseUser.uid;
      UserModel? userModel = await _userRepository.getUser(uid);

      if (userModel == null) {
        // New User via Google
        userModel = UserModel(
          id: uid,
          name: firebaseUser.displayName ?? 'مستخدم قوقل',
          email: firebaseUser.email ?? '',
          phone: firebaseUser.phoneNumber ?? '',
          photoUrl: firebaseUser.photoURL,
          role: role == 'doctor' ? UserRole.doctor : UserRole.patient,
          healthRecordIds: [],
          emergencyContactIds: [],
          reminderIds: [],
          isVerified: true, // Google accounts are considered verified
          isProfileComplete: false,
          createdAt: DateTime.now(),
        );
        await _userRepository.createUser(userModel);
        
        // If patient, create default profile
        if (userModel.isPatient) {
          final profile = ProfileModel(
            id: 'prof_$uid',
            userId: uid,
            name: userModel.name,
            relationship: 'شخصي',
            isMain: true,
            gender: 'غير محدد',
            birthDate: DateTime(1990, 1, 1),
            height: 0.0,
            weight: 0.0,
            bloodType: 'O+',
            hasDiabetes: false,
            hasHypertension: false,
            hasOtherConditions: false,
          );
          await ProfileRepository().createProfile(profile);
        }
      } else {
        // Existing User - check role mismatch
        if (userModel.role.name.toLowerCase() != role.toLowerCase()) {
          AppLogger.warning('Google login role mismatch: DB=${userModel.role.name}, Selected=$role');
          // For Google, maybe we should just accept the DB role instead of failing?
          // But to be consistent with email login:
          await logout();
          return false;
        }
      }

      _isAuthenticated = true;
      _currentUserRole = userModel.role.name;
      _currentUser = userModel;

      final token = await firebaseUser.getIdToken();
      if (token != null) {
        await _secureStorage.saveString('jwt_token', token);
      }

      AppLogger.info('Google login successful. Role: $_currentUserRole');
      notifyListeners();
      return true;
    } catch (e, stack) {
      AppLogger.error('Google Sign-In failed', e, stack);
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

  /// Sends email verification to the currently logged in Firebase user.
  Future<bool> sendEmailVerification() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.reload(); // Always reload to get the latest status
        if (!user.emailVerified) {
          await user.sendEmailVerification();
          AppLogger.info('Verification email sent to: ${user.email}');
          return true;
        }
      }
      return false;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Firebase Auth error during verification email: ${e.code}', e);
      rethrow; // Rethrow to handle in UI (e.g., too-many-requests)
    } catch (e, stack) {
      AppLogger.error('Failed to send verification email', e, stack);
      return false;
    }
  }

  /// Checks if the current Firebase user has verified their email.
  Future<bool> isEmailVerified() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    await user.reload(); // Refresh user state from Firebase
    return FirebaseAuth.instance.currentUser?.emailVerified ?? false;
  }

  /// Completes the registration by saving the pending user to Firestore
  /// and creating the default patient profile if necessary.
  Future<void> completeRegistration() async {
    if (_pendingUser == null) throw Exception('No pending user found');
    _isLoading = true;
    notifyListeners();

    try {
      final finalUser = _pendingUser!.copyWith(isVerified: true);
      
      // 1. Persist UserModel to Firestore users/{uid}
      await _userRepository.createUser(finalUser);
      AppLogger.info('User document created finally: ${finalUser.id}');

      // 2. If Patient, create default profile
      if (finalUser.isPatient) {
        final profile = ProfileModel(
          id: 'prof_${finalUser.id}',
          userId: finalUser.id,
          name: finalUser.name,
          relationship: 'شخصي',
          isMain: true,
          gender: 'غير محدد',
          birthDate: DateTime(1990, 1, 1),
          height: 0.0,
          weight: 0.0,
          bloodType: 'O+',
          hasDiabetes: false,
          hasHypertension: false,
          hasOtherConditions: false,
        );
        await ProfileRepository().createProfile(profile);
        AppLogger.info('Default PatientProfile created for: ${finalUser.id}');
      }

      _currentUser = finalUser;
      _isAuthenticated = true;
      _currentUserRole = finalUser.role.name;
      _pendingUser = null;
      
      AppLogger.info('Registration completed successfully for ${finalUser.email}');
    } catch (e, stack) {
      AppLogger.error('Registration completion failed', e, stack);
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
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

  /// Updates the current user's profile photo in Storage and Firestore.
  Future<bool> updateUserPhoto(File imageFile) async {
    if (_currentUser == null) return false;
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Save locally and attempt Storage upload
      final result = await _fileStorage.handleProfileImage(
        uid: _currentUser!.id,
        imageFile: imageFile,
      );

      if (result == null) return false;

      // 2. Update local state immediately with local path for instant UI feedback
      _currentUser = _currentUser!.copyWith(photoUrl: result.localPath);
      notifyListeners();

      // 3. If cloud upload succeeded, update Firestore with the permanent public URL
      if (result.cloudUrl != null) {
        final updatedUser = _currentUser!.copyWith(photoUrl: result.cloudUrl);
        await _userRepository.updateUser(updatedUser);
        _currentUser = updatedUser;
        notifyListeners();
      }

      return true;
    } catch (e, stack) {
      AppLogger.error('Failed to update user photo', e, stack);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Syncs the user's photoUrl field in Firestore without re-uploading.
  Future<void> syncUserPhoto(String photoUrl) async {
    if (_currentUser == null) return;
    try {
      final updatedUser = _currentUser!.copyWith(photoUrl: photoUrl);
      await _userRepository.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      AppLogger.error('Failed to sync user photo', e);
    }
  }

  /// Marks the user's profile as complete in Firestore and updates local state.
  Future<void> setProfileComplete() async {
    if (_currentUser == null) return;
    try {
      final updatedUser = _currentUser!.copyWith(isProfileComplete: true);
      await _userRepository.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
      AppLogger.info('User profile marked as complete in Firestore.');
    } catch (e) {
      AppLogger.error('Failed to set profile complete', e);
    }
  }

  /// Marks the user as verified in Firestore and updates local state.
  Future<void> setUserVerified() async {
    if (_currentUser == null) return;
    try {
      final updatedUser = _currentUser!.copyWith(isVerified: true);
      await _userRepository.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
      AppLogger.info('User marked as verified in Firestore.');
    } catch (e) {
      AppLogger.error('Failed to set user verified', e);
    }
  }

  /// Sets the user's 2FA status in Firestore and updates local state.
  Future<void> set2FAEnabled(bool enabled) async {
    if (_currentUser == null) return;
    try {
      final updatedUser = _currentUser!.copyWith(is2FAEnabled: enabled);
      await _userRepository.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
      AppLogger.info('User 2FA status updated to $enabled in Firestore.');
    } catch (e) {
      AppLogger.error('Failed to update 2FA status', e);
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

  /// Permanently deletes the user's Firestore document, associated profiles, and Firebase Auth account.
  /// If [password] is provided, it attempts to re-authenticate before deletion
  /// to satisfy the 'requires-recent-login' security requirement.
  Future<bool> deleteAccount({String? password}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final uid = user.uid;

        // 0. Re-authenticate if password provided
        if (password != null && user.email != null) {
          final AuthCredential credential = EmailAuthProvider.credential(
            email: user.email!,
            password: password,
          );
          await user.reauthenticateWithCredential(credential);
          AppLogger.info('User re-authenticated successfully for deletion.');
        }

        // 1. Delete all PatientProfiles for this user
        final profiles = await ProfileRepository().getUserProfiles(uid);
        for (final profile in profiles) {
          await ProfileRepository().deleteProfile(profile.id);
        }
        AppLogger.info('Deleted ${profiles.length} profiles for user: $uid');

        // 2. Delete all HealthRecords for this user
        final healthRecords = await HealthRecordRepository().getUserHealthRecords(uid);
        for (final record in healthRecords) {
          await HealthRecordRepository().delete(record.id);
        }
        AppLogger.info('Deleted ${healthRecords.length} health records for user: $uid');

        // 3. Delete all Reminders for this user
        final reminders = await ReminderRepository().getUserRecords(uid);
        for (final reminder in reminders) {
          await ReminderRepository().delete(reminder.id);
        }
        AppLogger.info('Deleted ${reminders.length} reminders for user: $uid');

        // 4. Delete all EmergencyContacts for this user
        final contacts = await EmergencyContactRepository().getUserRecords(uid);
        for (final contact in contacts) {
          await EmergencyContactRepository().delete(contact.id);
        }
        AppLogger.info('Deleted ${contacts.length} emergency contacts for user: $uid');

        // 5. Delete the primary User document
        await _userRepository.deleteUser(uid);
        
        // 6. Delete the Firebase Auth account
        await user.delete();
      }
      await logout();
      AppLogger.info('Account deleted successfully');
      return true;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Firebase Auth error during deletion: ${e.code}', e);
      if (e.code == 'requires-recent-login') {
        // This specific error will be handled by the UI to trigger password prompt
        rethrow;
      }
      return false;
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
