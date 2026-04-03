import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'allergy_model.dart';

class AllergyRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('allergies');

  Future<void> create(AllergyModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create allergy', e, stack);
      rethrow;
    }
  }

  Future<AllergyModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return AllergyModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get allergy', e, stack);
      return null;
    }
  }

  Future<List<AllergyModel>> getRecordsForHealthRecord(String healthRecordId) async {
    try {
      final querySnapshot = await _collection.where('healthRecordId', isEqualTo: healthRecordId).get();
      return querySnapshot.docs.map((doc) => AllergyModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get allergies for health record', e, stack);
      return [];
    }
  }

  Future<void> update(AllergyModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update allergy', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete allergy', e, stack);
      rethrow;
    }
  }
}
