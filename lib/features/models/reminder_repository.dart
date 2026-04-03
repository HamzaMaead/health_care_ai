import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import '../../core/services/database_service.dart';
import 'reminder_model.dart';

class ReminderRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('reminders');
  final DatabaseService _dbService = DatabaseService();

  Future<void> create(ReminderModel record) async {
    try {
      // Local Database First
      await _dbService.insertReminder(record);

      // Async Firestore Sync
      _collection.doc(record.id).set(record.toMap()).catchError((e) {
        AppLogger.warning('Firestore sync failed for create, saved locally only: $e');
      });
    } catch (e, stack) {
      AppLogger.error('Failed to create reminders', e, stack);
      rethrow;
    }
  }

  Future<ReminderModel?> get(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return ReminderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get reminders from server', e, stack);
      return null;
    }
  }

  Future<List<ReminderModel>> getUserRecords(String userId) async {
    // Return Local SQLite First Strategy:
    final localReminders = await _dbService.getRemindersByUser(userId);
    
    // Background Sync
    _syncWithServer(userId);

    // If local is empty, we must wait for server explicitly
    if (localReminders.isEmpty) {
      try {
        final querySnapshot = await _collection.where('userId', isEqualTo: userId).get();
        final serverRecords = querySnapshot.docs.map((doc) => ReminderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
        
        // Save server records to local DB (wrapped in try-catch so it doesn't block UI if SQLite fails)
        try {
          for (var record in serverRecords) {
            await _dbService.insertReminder(record);
          }
        } catch (e) {
          AppLogger.warning('Failed to populate local SQLite with server records: $e');
        }

        return serverRecords;
      } catch (e, stack) {
         AppLogger.error('Failed to fetch from server', e, stack);
         return [];
      }
    }
    
    return localReminders;
  }

  Future<void> _syncWithServer(String userId) async {
    try {
      // Get Server Records
      final querySnapshot = await _collection.where('userId', isEqualTo: userId).get();
      final serverRecords = querySnapshot.docs.map((doc) => ReminderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
      
      // Get Local Records
      final localRecords = await _dbService.getRemindersByUser(userId);
      final serverRecordIds = serverRecords.map((e) => e.id).toSet();
      
      // 1. Save all server records to local DB (Upsert)
      for (var record in serverRecords) {
        await _dbService.insertReminder(record);
      }

      // 2. Push local-only records to server
      for (var localRecord in localRecords) {
        if (!serverRecordIds.contains(localRecord.id)) {
          _collection.doc(localRecord.id).set(localRecord.toMap()).catchError((e) {
             AppLogger.warning('Failed to sync local-only reminder to server: $e');
          });
        }
      }
    } catch (e) {
      AppLogger.warning('Background sync failed: $e');
    }
  }

  Future<void> update(ReminderModel record) async {
    try {
      // Local SQLite update
      await _dbService.updateReminder(record);

      // Async Firestore Sync
      _collection.doc(record.id).update(record.toMap()).catchError((e) {
        AppLogger.warning('Firestore sync failed for update, saved locally only: $e');
      });
    } catch (e, stack) {
      AppLogger.error('Failed to update reminders', e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id, {String? userId}) async {
    try {
      // Local SQLite delete
      await _dbService.deleteReminder(id);

      // Async Firestore Sync
      _collection.doc(id).delete().catchError((e) {
        AppLogger.warning('Firestore sync failed for delete, saved locally only: $e');
      });
    } catch (e, stack) {
      AppLogger.error('Failed to delete reminders', e, stack);
      rethrow;
    }
  }
}
