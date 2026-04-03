/// Defines the content type of a message.
/// Text is the baseline; others are future-proofed for media and calls.
enum MessageType {
  text,
  image,
  file,
  audio,
  video,
  call, // Call event notification (missed, answered, ended)
}

/// Represents a single message within a [ChatSessionModel].
///
/// Firestore path: `chat_sessions/{sessionId}/messages/{messageId}`
///
/// [senderId] is a FK → `users/{userId}`.
/// The receiver is implicitly the other participant in the [ChatSessionModel].
class MessageModel {
  final String id;

  /// FK → `chat_sessions/{sessionId}`
  final String sessionId;

  /// FK → `users/{userId}` — the user who sent this message
  final String senderId;

  /// The text body of the message. May be empty for non-text types.
  final String text;

  final DateTime timestamp;
  final bool isRead;
  final MessageType messageType;

  /// URL for image, file, audio, or video attachments. Null for text messages.
  final String? attachmentUrl;

  /// Filename for file attachments (e.g. "report.pdf")
  final String? attachmentName;

  /// For 'call' type: 'missed' | 'answered' | 'ended'
  final String? callStatus;

  /// Duration of call in seconds (for ended calls)
  final int? callDurationSeconds;

  const MessageModel({
    required this.id,
    required this.sessionId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isRead = false,
    this.messageType = MessageType.text,
    this.attachmentUrl,
    this.attachmentName,
    this.callStatus,
    this.callDurationSeconds,
  });

  // ── Serialization ───────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'senderId': senderId,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'messageType': messageType.name,
      'attachmentUrl': attachmentUrl,
      'attachmentName': attachmentName,
      'callStatus': callStatus,
      'callDurationSeconds': callDurationSeconds,
    };
  }

  factory MessageModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return MessageModel(
        id: id,
        sessionId: map['sessionId'] ?? '',
        senderId: map['senderId'] ?? '',
        text: map['text'] ?? '',
        timestamp: map['timestamp'] != null
            ? DateTime.parse(map['timestamp'])
            : DateTime.now(),
        isRead: map['isRead'] ?? false,
        messageType: MessageType.values.firstWhere(
          (e) => e.name == map['messageType'],
          orElse: () => MessageType.text,
        ),
        attachmentUrl: map['attachmentUrl'],
        attachmentName: map['attachmentName'],
        callStatus: map['callStatus'],
        callDurationSeconds: (map['callDurationSeconds'] as num?)?.toInt(),
      );
    } catch (e) {
      return MessageModel(
        id: id,
        sessionId: map['sessionId'] ?? '',
        senderId: map['senderId'] ?? '',
        text: 'خطأ في تحميل الرسالة',
        timestamp: DateTime.now(),
      );
    }
  }

  // ── Mutation ─────────────────────────────────────────────────────────────────

  MessageModel copyWith({bool? isRead}) {
    return MessageModel(
      id: id,
      sessionId: sessionId,
      senderId: senderId,
      text: text,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      messageType: messageType,
      attachmentUrl: attachmentUrl,
      attachmentName: attachmentName,
      callStatus: callStatus,
      callDurationSeconds: callDurationSeconds,
    );
  }
}
