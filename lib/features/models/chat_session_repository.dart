import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'chat_session_model.dart';

class ChatSessionRepository {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('chat_sessions');

  Future<ChatSessionModel> getOrCreateSession({
    required String patientId,
    required String doctorId,
  }) async {
    try {
      final existing = await _collection
          .where('patientId', isEqualTo: patientId)
          .where('doctorId', isEqualTo: doctorId)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        final doc = existing.docs.first;
        return ChatSessionModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      final docRef = _collection.doc();
      final session = ChatSessionModel(
        id: docRef.id,
        patientId: patientId,
        doctorId: doctorId,
        createdAt: DateTime.now(),
        isActive: true,
      );
      await docRef.set(session.toMap());
      AppLogger.info('New chat session created: ${docRef.id}');
      return session;
    } catch (e, stack) {
      AppLogger.error('Failed to get or create session', e, stack);
      rethrow;
    }
  }

  Future<ChatSessionModel?> getSession(String sessionId) async {
    try {
      final doc = await _collection.doc(sessionId).get();
      if (!doc.exists) return null;
      return ChatSessionModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    } catch (e, stack) {
      AppLogger.error('Failed to get session', e, stack);
      return null;
    }
  }

  // orderBy removed to avoid requiring a Firestore composite index.
  // Results are sorted client-side instead.
  Stream<List<ChatSessionModel>> streamSessionsForUser(String userId) {
    return _collection
        .where('patientId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ChatSessionModel.fromMap(d.id, d.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => (b.lastMessageAt ?? b.createdAt).compareTo(a.lastMessageAt ?? a.createdAt));
      return list;
    });
  }

  // orderBy removed to avoid requiring a Firestore composite index.
  // Results are sorted client-side instead.
  Stream<List<ChatSessionModel>> streamSessionsAsDoctor(String doctorId) {
    return _collection
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ChatSessionModel.fromMap(d.id, d.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => (b.lastMessageAt ?? b.createdAt).compareTo(a.lastMessageAt ?? a.createdAt));
      return list;
    });
  }

  Future<void> updateLastMessage({
    required String sessionId,
    required String text,
    required String senderId,
    required DateTime timestamp,
  }) async {
    try {
      await _collection.doc(sessionId).update({
        'lastMessageText': text,
        'lastMessageSenderId': senderId,
        'lastMessageAt': timestamp.toIso8601String(),
      });
    } catch (e, stack) {
      AppLogger.error('Failed to update last message on session', e, stack);
    }
  }

  Future<void> closeSession(String sessionId) async {
    try {
      await _collection.doc(sessionId).update({'isActive': false});
      AppLogger.info('Session closed: $sessionId');
    } catch (e, stack) {
      AppLogger.error('Failed to close session', e, stack);
      rethrow;
    }
  }
}

