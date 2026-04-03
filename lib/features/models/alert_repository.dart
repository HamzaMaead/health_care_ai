import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'alert_model.dart';

class AlertRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('alerts');

  Future<void> create(AlertModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create alerts', e, stack);
      rethrow;
    }
  }

  Future<AlertModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return AlertModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get alerts', e, stack);
      return null;
    }
  }

  Future<List<AlertModel>> getRecordsForHealthRecord(String healthRecordId) async {
    try {
      final querySnapshot = await _collection.where('healthRecordId', isEqualTo: healthRecordId).get();
      return querySnapshot.docs.map((doc) => AlertModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get alerts for health record', e, stack);
      return [];
    }
  }

  Future<void> update(AlertModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update alerts', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete alerts', e, stack);
      rethrow;
    }
  }
}
