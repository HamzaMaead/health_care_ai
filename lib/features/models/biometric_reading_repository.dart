import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'biometric_reading_model.dart';

class BiometricReadingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _userCollection(String userId) {
    return _firestore.collection('patients').doc(userId).collection('biometric_readings');
  }

  Future<void> create(BiometricReadingModel record) async {
    try {
      await _userCollection(record.userId).doc(record.id).set(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to create biometric reading', e, stack);
      rethrow;
    }
  }

  Future<BiometricReadingModel?> get(String userId, String id) async {
    try {
      final doc = await _userCollection(userId).doc(id).get();
      if (!doc.exists) return null;
      return BiometricReadingModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get biometric reading', e, stack);
      return null;
    }
  }

  Future<List<BiometricReadingModel>> getUserMeasurements(String userId) async {
    try {
      final querySnapshot = await _userCollection(userId).get();
      return querySnapshot.docs
          .map((doc) => BiometricReadingModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e, stack) {
      AppLogger.error('Failed to get biometric readings for user', e, stack);
      return [];
    }
  }

  Future<void> update(BiometricReadingModel record) async {
    try {
      await _userCollection(record.userId).doc(record.id).update(record.toMap());
    } catch (e, stack) {
      AppLogger.error('Failed to update biometric reading', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String userId, String id) async {
    try {
      await _userCollection(userId).doc(id).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete biometric reading', e, stack);
      rethrow;
    }
  }
}
