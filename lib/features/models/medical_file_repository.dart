import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'medical_file_model.dart';

class MedicalFileRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('medical_files');

  Future<void> create(MedicalFileModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create medical file', e, stack);
      rethrow;
    }
  }

  Future<List<MedicalFileModel>> getFilesForProfile(String profileId) async {
    try {
      final querySnapshot = await _collection
          .where('profileId', isEqualTo: profileId)
          .orderBy('subtitle', descending: true) // Sort by date
          .get();
      return querySnapshot.docs.map((doc) => MedicalFileModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get medical files for profile', e, stack);
      return [];
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete medical file', e, stack);
      rethrow;
    }
  }
}
