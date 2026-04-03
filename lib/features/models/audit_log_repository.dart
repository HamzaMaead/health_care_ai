import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'audit_log_model.dart';

class AuditLogRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('audit_logs');

  Future<void> create(AuditLogModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create audit log', e, stack);
      rethrow;
    }
  }

  Future<List<AuditLogModel>> getLogsForProfile(String profileId) async {
    try {
      final querySnapshot = await _collection
          .where('profileId', isEqualTo: profileId)
          .orderBy('time', descending: true)
          .get();
      return querySnapshot.docs.map((doc) => AuditLogModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get audit logs for profile', e, stack);
      return [];
    }
  }

  Future<List<AuditLogModel>> getLogsForUser(String userId) async {
    try {
      final querySnapshot = await _collection
          .where('userId', isEqualTo: userId)
          .orderBy('time', descending: true)
          .get();
      return querySnapshot.docs.map((doc) => AuditLogModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get audit logs for user', e, stack);
      return [];
    }
  }
}
