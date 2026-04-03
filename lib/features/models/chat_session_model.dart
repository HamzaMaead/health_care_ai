/// Represents an active or historical consultation session between a patient
/// and a doctor.
///
/// Firestore path: `chat_sessions/{sessionId}`
/// Messages path:  `chat_sessions/{sessionId}/messages/{messageId}`
///
/// Both patientId and doctorId are foreign keys referencing the `users`
/// collection — per Ironclad Rule 1 & 2 (Doctor is a User, no DoctorProfile).
class ChatSessionModel {
  final String id;

  /// FK → users (where role == 'patient')
  final String patientId;

  /// FK → users (where role == 'doctor')
  final String doctorId;

  final DateTime createdAt;
  final DateTime? lastMessageAt;
  final String? lastMessageText;

  /// Sender of the last message ('patient' | 'doctor') — for UI badge logic
  final String? lastMessageSenderId;

  /// Whether the session is currently open/active
  final bool isActive;

  /// Unread message count for the current viewer (managed client-side or via
  /// a Firestore counter field)
  final int unreadCount;

  // ── Future-proofing: Video / Audio calls ──────────────────────────────────

  /// ID of an active call session (e.g. Agora/WebRTC channel name). Null when
  /// no call is in progress.
  final String? callSessionId;

  /// 'video' | 'audio' | null
  final String? callType;

  const ChatSessionModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.createdAt,
    this.lastMessageAt,
    this.lastMessageText,
    this.lastMessageSenderId,
    this.isActive = true,
    this.unreadCount = 0,
    this.callSessionId,
    this.callType,
  });

  // ── Serialization ───────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'createdAt': createdAt.toIso8601String(),
      'lastMessageAt': lastMessageAt?.toIso8601String(),
      'lastMessageText': lastMessageText,
      'lastMessageSenderId': lastMessageSenderId,
      'isActive': isActive,
      'unreadCount': unreadCount,
      'callSessionId': callSessionId,
      'callType': callType,
    };
  }

  factory ChatSessionModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return ChatSessionModel(
        id: id,
        patientId: map['patientId'] ?? '',
        doctorId: map['doctorId'] ?? '',
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'])
            : DateTime.now(),
        lastMessageAt: map['lastMessageAt'] != null
            ? DateTime.tryParse(map['lastMessageAt'])
            : null,
        lastMessageText: map['lastMessageText'],
        lastMessageSenderId: map['lastMessageSenderId'],
        isActive: map['isActive'] ?? true,
        unreadCount: (map['unreadCount'] as num?)?.toInt() ?? 0,
        callSessionId: map['callSessionId'],
        callType: map['callType'],
      );
    } catch (e) {
      return ChatSessionModel(
        id: id,
        patientId: map['patientId'] ?? '',
        doctorId: map['doctorId'] ?? '',
        createdAt: DateTime.now(),
      );
    }
  }

  // ── Mutation ─────────────────────────────────────────────────────────────────

  ChatSessionModel copyWith({
    String? lastMessageText,
    String? lastMessageSenderId,
    DateTime? lastMessageAt,
    bool? isActive,
    int? unreadCount,
    String? callSessionId,
    String? callType,
  }) {
    return ChatSessionModel(
      id: id,
      patientId: patientId,
      doctorId: doctorId,
      createdAt: createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessageText: lastMessageText ?? this.lastMessageText,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      isActive: isActive ?? this.isActive,
      unreadCount: unreadCount ?? this.unreadCount,
      callSessionId: callSessionId ?? this.callSessionId,
      callType: callType ?? this.callType,
    );
  }
}
