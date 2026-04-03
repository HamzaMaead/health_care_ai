import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'imaging_result_model.dart';

class ImagingResultRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('imaging_results');

  Future<void> create(ImagingResultModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create imaging_results', e, stack);
      rethrow;
    }
  }

  Future<ImagingResultModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return ImagingResultModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get imaging_results', e, stack);
      return null;
    }
  }

  Future<List<ImagingResultModel>> getRecordsForHealthRecord(String healthRecordId) async {
    try {
      final querySnapshot = await _collection.where('healthRecordId', isEqualTo: healthRecordId).get();
      return querySnapshot.docs.map((doc) => ImagingResultModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get imaging_results for health record', e, stack);
      return [];
    }
  }

  Future<void> update(ImagingResultModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update imaging_results', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete imaging_results', e, stack);
      rethrow;
    }
  }
}
