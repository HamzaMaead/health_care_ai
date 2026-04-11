import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'profile_model.dart';

class ProfileRepository {
  final CollectionReference profilesCollection = FirebaseFirestore.instance.collection('profiles');

  Future<void> createProfile(ProfileModel profile) async {
    try {
      final data = profile.toMap();
      // Ensure local paths are never persisted to Firestore
      if (data['photoUrl'] != null && !data['photoUrl'].toString().startsWith('http')) {
        data.remove('photoUrl');
      }
      await profilesCollection.doc(profile.id).set(data);
      AppLogger.info('Profile created successfully: ${profile.id}');
    } catch (e, stack) {
      AppLogger.error('Failed to create profile', e, stack);
      rethrow;
    }
  }

  Future<ProfileModel?> getProfile(String id) async {
    try {
      final doc = await profilesCollection.doc(id).get();
      if (!doc.exists) return null;
      final data = doc.data() as Map<String, dynamic>;
      return ProfileModel.fromMap(id, data);
    } catch (e, stack) {
      AppLogger.error('Failed to get profile: $id', e, stack);
      return null;
    }
  }
  
  Future<List<ProfileModel>> getUserProfiles(String userId) async {
    try {
      final querySnapshot = await profilesCollection.where('userId', isEqualTo: userId).get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ProfileModel.fromMap(doc.id, data);
      }).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get profiles for user: $userId', e, stack);
      return [];
    }
  }

  Future<void> updateProfile(ProfileModel profile) async {
    try {
      final data = profile.toMap();
      // Ensure local paths are never persisted to Firestore
      if (data['photoUrl'] != null && !data['photoUrl'].toString().startsWith('http')) {
        data.remove('photoUrl');
      }
      await profilesCollection.doc(profile.id).update(data);
      AppLogger.info('Profile updated successfully: ${profile.id}');
    } catch (e, stack) {
      AppLogger.error('Failed to update profile', e, stack);
      rethrow;
    }
  }

  Future<void> deleteProfile(String id) async {
    try {
      await profilesCollection.doc(id).delete();
      AppLogger.info('Profile deleted successfully: $id');
    } catch (e, stack) {
      AppLogger.error('Failed to delete profile', e, stack);
      rethrow;
    }
  }
}
