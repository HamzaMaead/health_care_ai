import 'dart:async';
import 'package:flutter/foundation.dart';
import '../utils/app_logger.dart';
import '../../features/models/chat_session_model.dart';
import '../../features/models/chat_session_repository.dart';
import '../../features/models/message_model.dart';
import '../../features/models/message_repository.dart';
import '../../features/models/user_model.dart';
import '../../features/models/user_repository.dart';
import '../services/notification_service.dart';
import '../services/chat_local_cache.dart';

/// Central state manager for all chat functionality.
///
/// Responsibilities:
/// 1. Stream all chat sessions for the current user (patient or doctor)
/// 2. Track total unread message count for the app badge
/// 3. Fire local notifications when a new message arrives while app is open
/// 4. Write messages to local SQLite cache for offline access
class ChatProvider extends ChangeNotifier {
  final ChatSessionRepository _sessionRepo = ChatSessionRepository();
  final MessageRepository _messageRepo = MessageRepository();
  final UserRepository _userRepo = UserRepository();
  final ChatLocalCache _localCache = ChatLocalCache();

  // ── State ─────────────────────────────────────────────────────────────────────
  List<ChatSessionModel> _sessions = [];
  /// Map of sessionId → other participant's UserModel (for display)
  final Map<String, UserModel> _sessionUsers = {};
  int _totalUnread = 0;
  bool _isLoading = false;
  String? _currentUserId;
  UserRole? _currentUserRole;

  // Active subscriptions
  StreamSubscription<List<ChatSessionModel>>? _sessionsSubscription;
  // Per-session message listeners for notification firing
  final Map<String, StreamSubscription<List<MessageModel>>> _messageListeners = {};
  // Track the last known message count per session to detect new arrivals
  final Map<String, int> _lastMessageCounts = {};

  List<ChatSessionModel> get sessions => _sessions;
  Map<String, UserModel> get sessionUsers => _sessionUsers;
  int get totalUnread => _totalUnread;
  bool get isLoading => _isLoading;

  // ── Initialization ────────────────────────────────────────────────────────────

  /// Call this after login with the current user's ID and role.
  Future<void> initialize(String userId, UserRole role) async {
    if (_currentUserId == userId) return; // Already initialized
    _currentUserId = userId;
    _currentUserRole = role;

    AppLogger.info('ChatProvider initializing for user: $userId (${role.name})');
    await _localCache.init();
    _startSessionStream();
  }

  /// Tears down all streams — call this on logout.
  Future<void> dispose() async {
    await _sessionsSubscription?.cancel();
    for (final sub in _messageListeners.values) {
      await sub.cancel();
    }
    _messageListeners.clear();
    _sessions = [];
    _sessionUsers.clear();
    _totalUnread = 0;
    _currentUserId = null;
    _currentUserRole = null;
    super.dispose();
  }

  // ── Session Stream ────────────────────────────────────────────────────────────

  void _startSessionStream() {
    _isLoading = true;
    notifyListeners();

    final uid = _currentUserId;
    if (uid == null) return;

    // Choose the correct stream based on role
    final Stream<List<ChatSessionModel>> sessionStream =
        _currentUserRole == UserRole.doctor
            ? _sessionRepo.streamSessionsAsDoctor(uid)
            : _sessionRepo.streamSessionsForUser(uid);

    _sessionsSubscription = sessionStream.listen(
      (sessions) async {
        _sessions = sessions;
        _totalUnread = sessions.fold(0, (sum, s) => sum + s.unreadCount);
        _isLoading = false;

        // Fetch the other participant's UserModel for new sessions
        await _fetchMissingSessionUsers(sessions);

        // Attach per-message listeners to detect new messages
        _attachMessageListeners(sessions);

        notifyListeners();
      },
      onError: (e, stack) {
        AppLogger.error('ChatProvider session stream error', e, stack);
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> _fetchMissingSessionUsers(
      List<ChatSessionModel> sessions) async {
    final uid = _currentUserId;
    if (uid == null) return;

    for (final session in sessions) {
      // The "other user" is the one who is NOT the current user
      final otherUserId =
          uid == session.patientId ? session.doctorId : session.patientId;

      if (!_sessionUsers.containsKey(session.id)) {
        try {
          final user = await _userRepo.getUser(otherUserId);
          if (user != null) {
            _sessionUsers[session.id] = user;
          }
        } catch (e) {
          AppLogger.warning(
              'Could not fetch user $otherUserId for session ${session.id}');
        }
      }
    }
    notifyListeners();
  }

  // ── Per-Message Listeners (notification + cache) ──────────────────────────────

  void _attachMessageListeners(List<ChatSessionModel> sessions) {
    final uid = _currentUserId;
    if (uid == null) return;

    // Cancel listeners for sessions that no longer exist
    final currentIds = sessions.map((s) => s.id).toSet();
    final toRemove = _messageListeners.keys
        .where((id) => !currentIds.contains(id))
        .toList();
    for (final id in toRemove) {
      _messageListeners[id]?.cancel();
      _messageListeners.remove(id);
    }

    for (final session in sessions) {
      if (_messageListeners.containsKey(session.id)) continue;

      _messageListeners[session.id] =
          _messageRepo.streamMessages(session.id).listen(
        (messages) async {
          final prevCount = _lastMessageCounts[session.id] ?? messages.length;

          // Only process truly NEW messages (not initial load)
          if (messages.length > prevCount) {
            // Since stream is newest-first, new messages are at the beginning
            final newMessagesCount = messages.length - prevCount;
            final newMessages = messages.sublist(0, newMessagesCount).reversed.toList();

            for (final msg in newMessages) {
              // Only notify for messages from the OTHER person
              if (msg.senderId != uid) {
                final sender = _sessionUsers[session.id];
                final senderName = sender?.name ?? 'رسالة جديدة';

                // Fire local notification
                await NotificationService.showChatNotification(
                  sessionId: session.id,
                  senderName: senderName,
                  messageText: msg.messageType == MessageType.text
                      ? msg.text
                      : '[${msg.messageType.name}]',
                );

                // Write to local SQLite cache
                await _localCache.insertMessage(msg);
              }
            }
          }

          _lastMessageCounts[session.id] = messages.length;
        },
        onError: (e) => AppLogger.error(
            'Message listener error for ${session.id}', e),
      );
    }
  }

  // ── Cache Access ──────────────────────────────────────────────────────────────

  /// Returns cached messages for a session (for offline / fast initial load).
  Future<List<MessageModel>> getCachedMessages(String sessionId) {
    return _localCache.getMessages(sessionId);
  }

  /// Clears cache for a specific session.
  Future<void> clearSessionCache(String sessionId) {
    return _localCache.clearSession(sessionId);
  }

  /// حذف كافة الرسائل من السيرفر ومن الذاكرة المحلية
  Future<void> clearFullChatHistory(String sessionId) async {
    try {
      // 1. مسح من السيرفر
      await _messageRepo.clearChatHistory(sessionId);
      
      // 2. مسح من الذاكرة المحلية
      await _localCache.clearSession(sessionId);
      
      notifyListeners();
    } catch (e) {
      AppLogger.error('Error clearing full chat history', e);
      rethrow;
    }
  }
}
