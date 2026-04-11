import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'user_model.dart';

class UserRepository {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('users');

  // ── Write ────────────────────────────────────────────────────────────────────

  Future<void> createUser(UserModel user) async {
    try {
      final data = user.toMap();
      // Ensure local paths are never persisted to Firestore
      if (data['photoUrl'] != null && !data['photoUrl'].toString().startsWith('http')) {
        data.remove('photoUrl');
      }
      await _collection.doc(user.id).set(data);
      AppLogger.info('User created: ${user.id}');
    } catch (e, stack) {
      AppLogger.error('Failed to create user', e, stack);
      rethrow;
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      final data = user.toMap();
      // Ensure local paths are never persisted to Firestore
      if (data['photoUrl'] != null && !data['photoUrl'].toString().startsWith('http')) {
        data.remove('photoUrl');
      }
      await _collection.doc(user.id).update(data);
      AppLogger.info('User updated: ${user.id}');
    } catch (e, stack) {
      AppLogger.error('Failed to update user', e, stack);
      rethrow;
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _collection.doc(id).delete();
      AppLogger.info('User deleted: $id');
    } catch (e, stack) {
      AppLogger.error('Failed to delete user', e, stack);
      rethrow;
    }
  }

  // ── Read (single) ────────────────────────────────────────────────────────────

  Future<UserModel?> getUser(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get user: $id', e, stack);
      return null;
    }
  }

  Stream<UserModel?> streamUser(String id) {
    return _collection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    });
  }

  // ── Read (doctors) ───────────────────────────────────────────────────────────
  // Per Ironclad Rule 1: Doctors are Users with role == 'doctor'.
  // No separate DoctorProfile collection is used.

  /// Fetches all users with role == 'doctor'.
  /// Used for the Doctor Discovery screen (Phase 3).
  Future<List<UserModel>> getDoctors() async {
    try {
      final snapshot = await _collection
          .where('role', isEqualTo: UserRole.doctor.name)
          .get();
      return snapshot.docs
          .map((doc) =>
              UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e, stack) {
      AppLogger.error('Failed to fetch doctors', e, stack);
      return [];
    }
  }

  /// Real-time stream of all doctors.
  /// Used to keep the Doctor Discovery UI in sync automatically.
  Stream<List<UserModel>> streamDoctors() {
    return _collection
        .where('role', isEqualTo: UserRole.doctor.name)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  /// Fetches doctors filtered by specialization.
  Future<List<UserModel>> getDoctorsBySpecialization(
      String specialization) async {
    try {
      final snapshot = await _collection
          .where('role', isEqualTo: UserRole.doctor.name)
          .where('specialization', isEqualTo: specialization)
          .get();
      return snapshot.docs
          .map((doc) =>
              UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e, stack) {
      AppLogger.error('Failed to fetch doctors by specialization', e, stack);
      return [];
    }
  }

  // ── Read (patients) ──────────────────────────────────────────────────────────

  Future<List<UserModel>> getPatients() async {
    try {
      final snapshot = await _collection
          .where('role', isEqualTo: UserRole.patient.name)
          .get();
      return snapshot.docs
          .map((doc) =>
              UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e, stack) {
      AppLogger.error('Failed to fetch patients', e, stack);
      return [];
    }
  }
}
