import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'surgery_model.dart';

class SurgeryRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('surgeries');

  Future<void> create(SurgeryModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create surgery', e, stack);
      rethrow;
    }
  }

  Future<SurgeryModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return SurgeryModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get surgery', e, stack);
      return null;
    }
  }

  Future<List<SurgeryModel>> getRecordsForHealthRecord(String healthRecordId) async {
    try {
      final querySnapshot = await _collection.where('healthRecordId', isEqualTo: healthRecordId).get();
      return querySnapshot.docs.map((doc) => SurgeryModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get surgeries for health record', e, stack);
      return [];
    }
  }

  Future<void> update(SurgeryModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update surgery', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete surgery', e, stack);
      rethrow;
    }
  }
}
