import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'share_model.dart';

class ShareRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('shares');

  Future<void> create(ShareModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create share', e, stack);
      rethrow;
    }
  }

  Future<ShareModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return ShareModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get share', e, stack);
      return null;
    }
  }

  Future<List<ShareModel>> getSharesForProfile(String profileId) async {
    try {
      final querySnapshot = await _collection
          .where('profileId', isEqualTo: profileId)
          .orderBy('createdAt', descending: true)
          .get();
      return querySnapshot.docs.map((doc) => ShareModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get shares for profile', e, stack);
      return [];
    }
  }

  Future<void> update(ShareModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update share', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete share', e, stack);
      rethrow;
    }
  }

  Future<void> revokeAccess(String id) async {
    try {
      await _collection.doc(id).update({'status': 'Revoked'});
    } catch (e, stack) {
      AppLogger.error('Failed to revoke access', e, stack);
      rethrow;
    }
  }
}
