
class AuditLogModel {
  final String id;
  final String userId;
  final String profileId;
  final String title;
  final String details;
  final DateTime time;
  final String action; // view, update, share, security

  AuditLogModel({
    required this.id,
    required this.userId,
    required this.profileId,
    required this.title,
    required this.details,
    required this.time,
    required this.action,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'profileId': profileId,
      'time': time.toIso8601String(),
      'action': action,
      'title': title,
      'details': details,
    };
  }

  factory AuditLogModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return AuditLogModel(
        id: id,
        userId: map['userId'] ?? '',
        profileId: map['profileId'] ?? '',
        time: map['time'] != null ? DateTime.parse(map['time']) : DateTime.now(),
        action: map['action'] ?? map['type'] ?? 'info',
        title: map['title'] ?? '',
        details: map['details'] ?? '',
      );
    } catch (e) {
      return AuditLogModel(
        id: id,
        userId: map['userId'] ?? '',
        profileId: map['profileId'] ?? '',
        time: DateTime.now(),
        action: map['action'] ?? map['type'] ?? 'error',
        title: 'خطأ تشفير',
        details: 'تعذر فك تشفير البيانات',
      );
    }
  }
}
