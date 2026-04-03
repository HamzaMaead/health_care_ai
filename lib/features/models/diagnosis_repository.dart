import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'diagnosis_model.dart';

class DiagnosisRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('diagnoses');

  Future<void> create(DiagnosisModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create diagnoses', e, stack);
      rethrow;
    }
  }

  Future<DiagnosisModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return DiagnosisModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get diagnoses', e, stack);
      return null;
    }
  }

  Future<List<DiagnosisModel>> getRecordsForHealthRecord(String healthRecordId) async {
    try {
      final querySnapshot = await _collection.where('healthRecordId', isEqualTo: healthRecordId).get();
      return querySnapshot.docs.map((doc) => DiagnosisModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get diagnoses for health record', e, stack);
      return [];
    }
  }

  Future<void> update(DiagnosisModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update diagnoses', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete diagnoses', e, stack);
      rethrow;
    }
  }
}
