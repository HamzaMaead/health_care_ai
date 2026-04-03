import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'emergency_contact_model.dart';

class EmergencyContactRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('emergency_contacts');

  Future<void> create(EmergencyContactModel record) async {
    try {
      await _collection.doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create emergency_contacts', e, stack);
      rethrow;
    }
  }

  Future<EmergencyContactModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return EmergencyContactModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get emergency_contacts', e, stack);
      return null;
    }
  }

  Future<List<EmergencyContactModel>> getUserRecords(String userId) async {
    try {
      final querySnapshot = await _collection.where('userId', isEqualTo: userId).get();
      return querySnapshot.docs.map((doc) => EmergencyContactModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get emergency_contacts for user', e, stack);
      return [];
    }
  }

  Future<void> update(EmergencyContactModel record) async {
    try {
      await _collection.doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update emergency_contacts', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete emergency_contacts', e, stack);
      rethrow;
    }
  }
}
