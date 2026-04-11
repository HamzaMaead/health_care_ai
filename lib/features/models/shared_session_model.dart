
enum ShareType {
  consultation, // استشارة سريعة - بيانات محدودة
  profile,      // الملف الطبي الكامل - جميع البيانات
  full,         // وصول كامل للطوارئ
}

/// ⚠️ THE SINGLE SOURCE OF TRUTH for all sharing sessions.
///
/// Firestore path: `shared_sessions/{sessionId}`
///
/// Access is controlled by THREE guards:
///   1. isExpired  → time-based, computed from expiresAt
///   2. isRevoked  → explicit revocation by the patient
///   3. selectedModules → allowlist of data types the doctor can see
class SharedSessionModel {
  final String id;

  /// FK → users (where role == 'patient')
  final String patientId;

  /// Cryptographically secure random token (32 chars). Encoded into URL/QR.
  final String token;

  final ShareType shareType;

  /// The EXACT list of data module IDs the patient permitted.
  /// Valid values: 'diagnoses', 'medications', 'allergies', 'vaccinations',
  ///               'lab_results', 'imaging_results', 'surgeries', 'visits',
  ///               'measurements', 'ai_insights', 'documents'
  final List<String> selectedModules;

  final DateTime createdAt;

  /// The exact moment access becomes permanently forbidden (set by patient).
  final DateTime expiresAt;

  /// Optional: set when sharing directly with a specific doctor.
  /// FK → users (where role == 'doctor')
  final String? doctorId;

  /// True if the patient explicitly revoked this share before expiry.
  final bool isRevoked;

  /// Timestamp of revocation (for audit log display).
  final DateTime? revokedAt;

  SharedSessionModel({
    required this.id,
    required this.patientId,
    required this.token,
    required this.shareType,
    required this.selectedModules,
    required this.createdAt,
    required this.expiresAt,
    this.doctorId,
    this.isRevoked = false,
    this.revokedAt,
  });

  // ── Access Control Getters ────────────────────────────────────────────────────

  /// True when the current time has passed expiresAt.
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// True when the session is fully inaccessible (expired OR revoked).
  bool get isInvalid => isExpired || isRevoked;

  /// Remaining valid time. Returns Duration.zero if already expired.
  Duration get remainingTime {
    final diff = expiresAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Human-readable remaining time (e.g. "2 ساعات و 14 دقيقة")
  String get remainingTimeLabel {
    final d = remainingTime;
    if (d == Duration.zero) return 'منتهية الصلاحية';
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0 && m > 0) return '$h ساعة و $m دقيقة';
    if (h > 0) return '$h ساعة';
    return '$m دقيقة';
  }

  // ── Serialization ─────────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'token': token,
      'shareType': shareType.name,
      'selectedModules': selectedModules,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'doctorId': doctorId,
      'isRevoked': isRevoked,
      'revokedAt': revokedAt?.toIso8601String(),
    };
  }

  factory SharedSessionModel.fromMap(
      String id, Map<String, dynamic> map) {
    return SharedSessionModel(
      id: id,
      patientId: map['patientId'] ?? '',
      token: map['token'] ?? '',
      shareType: ShareType.values.firstWhere(
        (e) => e.name == map['shareType'],
        orElse: () => ShareType.consultation,
      ),
      selectedModules: List<String>.from(map['selectedModules'] ?? []),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      expiresAt: map['expiresAt'] != null
          ? DateTime.parse(map['expiresAt'])
          : DateTime.now().add(const Duration(hours: 24)),
      doctorId: map['doctorId'],
      isRevoked: map['isRevoked'] ?? false,
      revokedAt: map['revokedAt'] != null
          ? DateTime.tryParse(map['revokedAt'])
          : null,
    );
  }

  SharedSessionModel copyWith({
    bool? isRevoked,
    DateTime? revokedAt,
  }) {
    return SharedSessionModel(
      id: id,
      patientId: patientId,
      token: token,
      shareType: shareType,
      selectedModules: selectedModules,
      createdAt: createdAt,
      expiresAt: expiresAt,
      doctorId: doctorId,
      isRevoked: isRevoked ?? this.isRevoked,
      revokedAt: revokedAt ?? this.revokedAt,
    );
  }
}

/// Human-readable Arabic labels for each sharing module ID.
const Map<String, String> shareModuleLabels = {
  'diagnoses': 'التشخيصات السابقة',
  'medications': 'الأدوية الحالية',
  'allergies': 'الحساسية',
  'vaccinations': 'التطعيمات',
  'measurements': 'القياسات الحيوية',
  'lab_results': 'نتائج المختبر',
  'imaging_results': 'نتائج التصوير',
  'surgeries': 'العمليات والإجراءات',
  'visits': 'الزيارات الطبية',
  'documents': 'المرفقات الطبية',
  'ai_insights': 'تحليلات الذكاء الاصطناعي',
};
