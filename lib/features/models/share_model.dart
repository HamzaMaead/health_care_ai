

class ShareModel {
  final String id;
  final String profileId;
  final String type; // Link, QR Code
  final String entity; // Healthcare provider name
  final List<String> sharedSections; // List of shared record types (e.g., medications, diagnoses)
  final DateTime createdAt;
  final DateTime expiresAt;
  final String status; // Active, Expired, Revoked
  final String accessCode; // Random code for access

  ShareModel({
    required this.id,
    required this.profileId,
    required this.type,
    required this.entity,
    required this.sharedSections,
    required this.createdAt,
    required this.expiresAt,
    required this.status,
    required this.accessCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'profileId': profileId,
      'type': type,
      'entity': entity,
      'sharedSections': sharedSections,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'status': status,
      'accessCode': accessCode,
    };
  }

  factory ShareModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return ShareModel(
        id: id,
        profileId: map['profileId'] ?? '',
        type: map['type'] ?? 'Link',
        entity: map['entity'] ?? 'Unknown',
        sharedSections: List<String>.from(map['sharedSections'] ?? []),
        createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
        expiresAt: map['expiresAt'] != null ? DateTime.parse(map['expiresAt']) : DateTime.now(),
        status: map['status'] ?? 'Active',
        accessCode: map['accessCode'] ?? '',
      );
    } catch (e) {
      return ShareModel(
        id: id,
        profileId: map['profileId'] ?? '',
        type: map['type'] ?? 'Link',
        entity: 'خطأ تشفير',
        sharedSections: [],
        createdAt: DateTime.now(),
        expiresAt: DateTime.now(),
        status: 'Error',
        accessCode: '',
      );
    }
  }
}
