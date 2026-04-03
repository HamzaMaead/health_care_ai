import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'health_record_model.dart';

class HealthRecordRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('health_records');

  Future<void> create(HealthRecordModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create health_records', e, stack);
      rethrow;
    }
  }

  Future<HealthRecordModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return HealthRecordModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get health_records', e, stack);
      return null;
    }
  }

  Future<List<HealthRecordModel>> getUserHealthRecords(String userId) async {
    try {
      final querySnapshot = await _collection.where('userId', isEqualTo: userId).get();
      return querySnapshot.docs.map((doc) => HealthRecordModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get health_records for user', e, stack);
      return [];
    }
  }

  Future<void> update(HealthRecordModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update health_records', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete health_records', e, stack);
      rethrow;
    }
  }
}
