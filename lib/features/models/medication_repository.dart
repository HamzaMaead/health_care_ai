import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'medication_model.dart';

class MedicationRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('medications');

  Future<void> create(MedicationModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create medications', e, stack);
      rethrow;
    }
  }

  Future<MedicationModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return MedicationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get medications', e, stack);
      return null;
    }
  }

  Future<List<MedicationModel>> getRecordsForHealthRecord(String healthRecordId) async {
    try {
      final querySnapshot = await _collection.where('healthRecordId', isEqualTo: healthRecordId).get();
      return querySnapshot.docs.map((doc) => MedicationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get medications for health record', e, stack);
      return [];
    }
  }

  Future<void> update(MedicationModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update medications', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete medications', e, stack);
      rethrow;
    }
  }
}
