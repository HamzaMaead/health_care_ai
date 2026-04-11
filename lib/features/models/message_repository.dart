import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';
import 'message_model.dart';

/// Repository for managing individual messages within a [ChatSessionModel].
///
/// Firestore path: `chat_sessions/{sessionId}/messages/{messageId}`
///
/// Messages are stored as a subcollection for scalability and security rule
/// isolation (only session participants can read/write).
class MessageRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _messages(String sessionId) => _firestore
      .collection('chat_sessions')
      .doc(sessionId)
      .collection('messages');

  // ── Send ─────────────────────────────────────────────────────────────────────

  /// Sends a message and updates the parent session's last-message preview
  /// atomically in a single Firestore batch.
  Future<void> sendMessage(MessageModel message) async {
    try {
      final batch = _firestore.batch();

      // 1. Write the message document
      final msgRef = _messages(message.sessionId).doc(message.id);
      batch.set(msgRef, message.toMap());

      // 2. Update the session preview
      final sessionRef = _firestore
          .collection('chat_sessions')
          .doc(message.sessionId);
      batch.update(sessionRef, {
        'lastMessageText': message.messageType == MessageType.text
            ? message.text
            : '[${message.messageType.name}]',
        'lastMessageSenderId': message.senderId,
        'lastMessageAt': message.timestamp.toIso8601String(),
      });

      await batch.commit();
      AppLogger.info('Message sent in session: ${message.sessionId}');
    } catch (e, stack) {
      AppLogger.error('Failed to send message', e, stack);
      rethrow;
    }
  }

  // ── Read (stream) ─────────────────────────────────────────────────────────────

  /// Returns a real-time stream of all messages in a session, ordered newest first.
  Stream<List<MessageModel>> streamMessages(String sessionId) {
    return _messages(sessionId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                MessageModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  // ── Read (fetch) ──────────────────────────────────────────────────────────────

  /// Fetches the last [limit] messages in a session (paginated).
  Future<List<MessageModel>> getMessages(
    String sessionId, {
    int limit = 30,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _messages(sessionId)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) =>
              MessageModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList()
          .reversed
          .toList(); // Reverse so oldest is first
    } catch (e, stack) {
      AppLogger.error('Failed to get messages for session: $sessionId', e, stack);
      return [];
    }
  }

  // ── Read / Write (isRead) ─────────────────────────────────────────────────────

  /// Marks a single message as read.
  Future<void> markMessageAsRead(String sessionId, String messageId) async {
    try {
      await _messages(sessionId).doc(messageId).update({'isRead': true});
    } catch (e, stack) {
      AppLogger.error('Failed to mark message as read', e, stack);
    }
  }

  /// Marks ALL unread messages in a session as read for a given viewer.
  /// [viewerId] = the current user's ID — only marks messages NOT sent by them.
  Future<void> markAllAsRead(String sessionId, String viewerId) async {
    try {
      // Fetch only unread messages (single field filter = no composite index needed).
      final unread = await _messages(sessionId)
          .where('isRead', isEqualTo: false)
          .get();

      if (unread.docs.isEmpty) return;

      final batch = _firestore.batch();
      int count = 0;
      for (final doc in unread.docs) {
        final data = doc.data() as Map<String, dynamic>;
        // Filter client-side to exclude viewer's own messages (don't mark your own as read)
        if (data['senderId'] != viewerId) {
          batch.update(doc.reference, {'isRead': true});
          count++;
        }
      }

      if (count > 0) {
        await batch.commit();
        AppLogger.info('Marked $count messages as read in $sessionId');
      }
    } catch (e, stack) {
      AppLogger.error('Failed to mark all messages as read', e, stack);
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────────

  Future<void> deleteMessage(String sessionId, String messageId) async {
    try {
      await _messages(sessionId).doc(messageId).delete();
    } catch (e, stack) {
      AppLogger.error('Failed to delete message', e, stack);
      rethrow;
    }
  }

  /// حذف كافة الرسائل في المحادثة
  Future<void> clearChatHistory(String sessionId) async {
    try {
      final messages = await _messages(sessionId).get();
      final batch = _firestore.batch();
      
      for (var doc in messages.docs) {
        batch.delete(doc.reference);
      }
      
      // تحديث الجلسة لإزالة معاينة آخر رسالة
      final sessionRef = _firestore.collection('chat_sessions').doc(sessionId);
      batch.update(sessionRef, {
        'lastMessageText': '',
        'lastMessageAt': null,
        'lastMessageSenderId': null,
      });

      await batch.commit();
      AppLogger.info('Chat history cleared for session: $sessionId');
    } catch (e, stack) {
      AppLogger.error('Failed to clear chat history', e, stack);
      rethrow;
    }
  }
}
