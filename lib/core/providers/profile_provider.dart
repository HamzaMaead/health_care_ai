import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'dart:io';
import '../services/file_storage_service.dart';
import '../utils/app_logger.dart';
import '../../features/models/profile_model.dart';
import '../../features/models/profile_repository.dart';
import 'auth_provider.dart';

/// Manages the family sub-profiles (PatientProfiles) for a patient user.
///
/// ⚠️ PATIENT LAW ENFORCEMENT:
/// This provider is ONLY meaningful for patients (role == 'patient').
/// Doctors (role == 'doctor') do NOT have profiles. All doctor metadata
/// lives directly on the UserModel. If the current user is a doctor,
/// this provider does nothing and stays empty.
class ProfileProvider extends ChangeNotifier {
  final AuthProvider authProvider;
  final ProfileRepository _repository = ProfileRepository();
  final FileStorageService _fileStorage = FileStorageService();

  bool _isLoading = false;
  ProfileModel? _currentProfile;
  List<ProfileModel> _availableProfiles = [];

  ProfileProvider(this.authProvider) {
    // Only fetch profiles for patients — Ironclad Patient Law
    if (authProvider.isAuthenticated && _isPatientUser) {
      fetchProfiles();
    }
  }

  bool get isLoading => _isLoading;
  ProfileModel? get currentProfile => _currentProfile;
  List<ProfileModel> get availableProfiles => _availableProfiles;

  /// Alias for availableProfiles used by UI screens
  List<ProfileModel> get profiles => _availableProfiles;

  /// True only if the current user is a patient
  bool get _isPatientUser => authProvider.currentUser?.isPatient == true;

  /// Refreshes profile data whenever AuthProvider changes.
  /// Doctors are silently ignored.
  void update(AuthProvider newAuth) {
    if (newAuth.isAuthenticated && newAuth.currentUser?.isPatient == true) {
      if (_availableProfiles.isEmpty) {
        fetchProfiles();
      }
    } else if (!newAuth.isAuthenticated) {
      _clearData();
    }
    // Doctors: do nothing. No profile creation, no fetch.
  }

  /// Fetches available profiles from Firestore.
  /// Guarded: only runs for patients.
  Future<void> fetchProfiles() async {
    // Guard: never run for doctors
    if (!_isPatientUser) {
      AppLogger.info('ProfileProvider.fetchProfiles() skipped — user is a doctor.');
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) {
        throw Exception('User is not logged into Firebase');
      }

      final profiles = await _repository.getUserProfiles(uid);
      _availableProfiles = profiles;

      if (_availableProfiles.isNotEmpty) {
        // Auto-select main profile if nothing is selected
        _currentProfile ??= _availableProfiles.firstWhere(
            (p) => p.isMain == true,
            orElse: () => _availableProfiles.first);
      } else {
        // Only create a default profile for PATIENTS with no profiles yet
        AppLogger.warning('No profiles found for patient $uid. Creating default.');
        final defaultProfile = ProfileModel(
          id: 'prof_$uid',
          userId: uid,
          name: authProvider.currentUser?.name ?? 'مستخدم',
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
        await _repository.createProfile(defaultProfile);
        _availableProfiles = [defaultProfile];
        _currentProfile = defaultProfile;
      }

      AppLogger.info('Fetched ${_availableProfiles.length} profiles for patient');
    } catch (e, stack) {
      AppLogger.error('Failed to fetch profiles', e, stack);
      _availableProfiles = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Switches the active profile being viewed
  void selectProfile(String profileId) {
    try {
      _currentProfile = _availableProfiles.firstWhere((p) => p.id == profileId);
      AppLogger.info('Switched active profile to: ${_currentProfile?.name}');
      notifyListeners();
    } catch (e) {
      AppLogger.warning('Attempted to select non-existent profile: $profileId');
    }
  }

  /// Alias for selectProfile used by UI screens
  void switchProfile(String profileId) => selectProfile(profileId);

  /// Deletes a profile from Firestore and removes it from the local list
  Future<void> deleteProfile(String profileId) async {
    try {
      await _repository.deleteProfile(profileId);
      _availableProfiles.removeWhere((p) => p.id == profileId);
      if (_currentProfile?.id == profileId) {
        _currentProfile =
            _availableProfiles.isNotEmpty ? _availableProfiles.first : null;
      }
      notifyListeners();
      AppLogger.info('Deleted profile: $profileId');
    } catch (e, stack) {
      AppLogger.error('Failed to delete profile', e, stack);
      rethrow;
    }
  }

  /// Creates a new profile and saves it to Firestore
  Future<void> createProfile(ProfileModel newProfile) async {
    try {
      await _repository.createProfile(newProfile);
      _availableProfiles.add(newProfile);
      _currentProfile = newProfile;
      notifyListeners();
      AppLogger.info('Created new profile: ${newProfile.name}');
    } catch (e, stack) {
      AppLogger.error('Failed to create profile', e, stack);
      rethrow;
    }
  }

  /// Updates an existing profile in Firestore
  Future<void> updateProfile(ProfileModel updatedProfile) async {
    try {
      await _repository.updateProfile(updatedProfile);
      final index =
          _availableProfiles.indexWhere((p) => p.id == updatedProfile.id);
      if (index != -1) {
        _availableProfiles[index] = updatedProfile;
      }
      if (_currentProfile?.id == updatedProfile.id) {
        _currentProfile = updatedProfile;
      }

      // Sync with UserModel if this is the main profile
      if (updatedProfile.isMain) {
        // We might want a general sync method in AuthProvider
        await authProvider.refreshCurrentUser();
      }

      notifyListeners();
      AppLogger.info('Updated profile: ${updatedProfile.name}');
    } catch (e, stack) {
      AppLogger.error('Failed to update profile', e, stack);
      rethrow;
    }
  }

  /// Updates a profile's photo in Storage and Firestore.
  Future<bool> updateProfilePhoto(String profileId, File imageFile) async {
    final uid = authProvider.currentUser?.id;
    if (uid == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      // 1. Save locally and attempt Storage upload
      final result = await _fileStorage.handleProfileImage(
        uid: uid,
        imageFile: imageFile,
        profileId: profileId,
      );

      if (result == null) return false;

      // 2. Update local state immediately with local path
      final index = _availableProfiles.indexWhere((p) => p.id == profileId);
      if (index != -1) {
        final localUpdatedProfile = _availableProfiles[index].copyWith(photoUrl: result.localPath);
        _availableProfiles[index] = localUpdatedProfile;
        if (_currentProfile?.id == profileId) {
          _currentProfile = localUpdatedProfile;
        }
        notifyListeners();
      }

      // 3. If cloud upload succeeded, update Firestore with permanent URL
      if (result.cloudUrl != null) {
        if (index != -1) {
          final cloudUpdatedProfile = _availableProfiles[index].copyWith(photoUrl: result.cloudUrl);
          await _repository.updateProfile(cloudUpdatedProfile);
          
          _availableProfiles[index] = cloudUpdatedProfile;
          if (_currentProfile?.id == profileId) {
            _currentProfile = cloudUpdatedProfile;
          }

          // 4. Sync with UserModel if this is the main profile
          if (cloudUpdatedProfile.isMain) {
            await authProvider.syncUserPhoto(result.cloudUrl!);
          }
          notifyListeners();
        }
      }

      return true;
    } catch (e, stack) {
      AppLogger.error('Failed to update profile photo', e, stack);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _clearData() {
    _currentProfile = null;
    _availableProfiles = [];
    notifyListeners();
  }
}
