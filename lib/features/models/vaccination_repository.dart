import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'vaccination_model.dart';

class VaccinationRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('vaccinations');

  Future<void> create(VaccinationModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create vaccinations', e, stack);
      rethrow;
    }
  }

  Future<VaccinationModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return VaccinationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get vaccinations', e, stack);
      return null;
    }
  }

  Future<List<VaccinationModel>> getRecordsForHealthRecord(String healthRecordId) async {
    try {
      final querySnapshot = await _collection.where('healthRecordId', isEqualTo: healthRecordId).get();
      return querySnapshot.docs.map((doc) => VaccinationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get vaccinations for health record', e, stack);
      return [];
    }
  }

  Future<void> update(VaccinationModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update vaccinations', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete vaccinations', e, stack);
      rethrow;
    }
  }
}
