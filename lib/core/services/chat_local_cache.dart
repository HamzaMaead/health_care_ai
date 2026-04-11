import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../features/models/message_model.dart';
import '../utils/app_logger.dart';

/// Local SQLite cache for chat messages.
///
/// Stores the last [maxMessagesPerSession] messages per session for
/// fast initial load and offline access.
///
/// Schema:
///   Table: chat_messages
///   Columns: id, sessionId, senderId, text, timestamp, isRead,
///            messageType, attachmentUrl, attachmentName
class ChatLocalCache {
  static final ChatLocalCache _instance = ChatLocalCache._internal();
  factory ChatLocalCache() => _instance;
  ChatLocalCache._internal();

  static const String _dbName = 'chat_cache.db';
  static const int _dbVersion = 1;
  static const String _table = 'chat_messages';
  static const int maxMessagesPerSession = 100;

  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _dbName);
      _db = await openDatabase(
        path,
        version: _dbVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_table (
              id TEXT PRIMARY KEY,
              sessionId TEXT NOT NULL,
              senderId TEXT NOT NULL,
              text TEXT NOT NULL,
              timestamp TEXT NOT NULL,
              isRead INTEGER NOT NULL DEFAULT 0,
              messageType TEXT NOT NULL DEFAULT 'text',
              attachmentUrl TEXT,
              attachmentName TEXT
            )
          ''');
          await db.execute(
              'CREATE INDEX idx_session ON $_table (sessionId, timestamp)');
        },
      );
      AppLogger.info('ChatLocalCache initialized');
    } catch (e, stack) {
      AppLogger.error('Failed to initialize ChatLocalCache', e, stack);
    }
  }

  /// Inserts or replaces a message in the local cache.
  Future<void> insertMessage(MessageModel message) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.insert(
        _table,
        {
          'id': message.id,
          'sessionId': message.sessionId,
          'senderId': message.senderId,
          'text': message.text,
          'timestamp': message.timestamp.toIso8601String(),
          'isRead': message.isRead ? 1 : 0,
          'messageType': message.messageType.name,
          'attachmentUrl': message.attachmentUrl,
          'attachmentName': message.attachmentName,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Enforce max messages per session
      await _trimSession(db, message.sessionId);
    } catch (e, stack) {
      AppLogger.error('ChatLocalCache: failed to insert message', e, stack);
    }
  }

  /// Insert multiple messages at once (bulk load from Firestore stream).
  Future<void> insertMessages(List<MessageModel> messages) async {
    final db = _db;
    if (db == null || messages.isEmpty) return;
    try {
      final batch = db.batch();
      for (final message in messages) {
        batch.insert(
          _table,
          {
            'id': message.id,
            'sessionId': message.sessionId,
            'senderId': message.senderId,
            'text': message.text,
            'timestamp': message.timestamp.toIso8601String(),
            'isRead': message.isRead ? 1 : 0,
            'messageType': message.messageType.name,
            'attachmentUrl': message.attachmentUrl,
            'attachmentName': message.attachmentName,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);

      if (messages.isNotEmpty) {
        await _trimSession(db, messages.first.sessionId);
      }
    } catch (e, stack) {
      AppLogger.error('ChatLocalCache: failed to batch insert', e, stack);
    }
  }

  /// Returns cached messages for a session, ordered newest → oldest.
  Future<List<MessageModel>> getMessages(String sessionId) async {
    final db = _db;
    if (db == null) return [];
    try {
      final rows = await db.query(
        _table,
        where: 'sessionId = ?',
        whereArgs: [sessionId],
        orderBy: 'timestamp DESC',
        limit: maxMessagesPerSession,
      );
      return rows.map(_rowToMessage).toList();
    } catch (e, stack) {
      AppLogger.error('ChatLocalCache: failed to get messages', e, stack);
      return [];
    }
  }

  /// Marks a message as read in the local cache.
  Future<void> markAsRead(String messageId) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.update(
        _table,
        {'isRead': 1},
        where: 'id = ?',
        whereArgs: [messageId],
      );
    } catch (e) {
      AppLogger.error('ChatLocalCache: failed to mark as read', e);
    }
  }

  /// Deletes all cached messages for a session.
  Future<void> clearSession(String sessionId) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.delete(_table, where: 'sessionId = ?', whereArgs: [sessionId]);
    } catch (e) {
      AppLogger.error('ChatLocalCache: failed to clear session', e);
    }
  }

  /// Deletes the entire cache (e.g., on logout).
  Future<void> clearAll() async {
    final db = _db;
    if (db == null) return;
    try {
      await db.delete(_table);
      AppLogger.info('ChatLocalCache: all messages cleared');
    } catch (e) {
      AppLogger.error('ChatLocalCache: failed to clear all', e);
    }
  }

  // ── Private helpers ────────────────────────────────────────────────────────────

  /// Keeps only the latest [maxMessagesPerSession] rows for a session.
  Future<void> _trimSession(Database db, String sessionId) async {
    try {
      final count = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM $_table WHERE sessionId = ?',
        [sessionId],
      ))!;

      if (count > maxMessagesPerSession) {
        final excess = count - maxMessagesPerSession;
        await db.rawDelete('''
          DELETE FROM $_table WHERE id IN (
            SELECT id FROM $_table
            WHERE sessionId = ?
            ORDER BY timestamp ASC
            LIMIT ?
          )
        ''', [sessionId, excess]);
      }
    } catch (e) {
      AppLogger.warning('ChatLocalCache: trim failed for $sessionId');
    }
  }

  MessageModel _rowToMessage(Map<String, dynamic> row) {
    return MessageModel(
      id: row['id'] as String,
      sessionId: row['sessionId'] as String,
      senderId: row['senderId'] as String,
      text: row['text'] as String,
      timestamp: DateTime.parse(row['timestamp'] as String),
      isRead: (row['isRead'] as int) == 1,
      messageType: MessageType.values.firstWhere(
        (e) => e.name == row['messageType'],
        orElse: () => MessageType.text,
      ),
      attachmentUrl: row['attachmentUrl'] as String?,
      attachmentName: row['attachmentName'] as String?,
    );
  }
}
