enum UserRole { patient, doctor }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? photoUrl;
  final UserRole role;

  // ── Doctor-only fields (nullable — null for patients) ─────────────────────
  // Per Ironclad Rule 1: Doctors DO NOT have a separate DoctorProfile table.
  // All doctor metadata lives directly on this model.
  final String? specialization;
  final String? licenseNumber;
  final String? workplace;
  final String? bio;
  final int? experienceYears;
  final String? workAddress;
  final String? workingHours;
  final String? contactLinks;

  // ── Relational IDs ──────────────────────────────────────────────────────────
  final List<String> healthRecordIds;
  final List<String> emergencyContactIds;
  final List<String> reminderIds;
  final bool isProfileComplete;
  final bool isVerified;
  final bool is2FAEnabled;

  // ── Timestamps ──────────────────────────────────────────────────────────────
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl,
    required this.role,
    this.specialization,
    this.licenseNumber,
    this.workplace,
    this.bio,
    this.experienceYears,
    this.workAddress,
    this.workingHours,
    this.contactLinks,
    required this.healthRecordIds,
    required this.emergencyContactIds,
    required this.reminderIds,
    this.isProfileComplete = false,
    this.isVerified = false,
    this.is2FAEnabled = false,
    required this.createdAt,
    this.updatedAt,
  });

  // ── Convenience getters ─────────────────────────────────────────────────────
  bool get isDoctor => role == UserRole.doctor;
  bool get isPatient => role == UserRole.patient;

  // ── Serialization ───────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'role': role.name,
      // Doctor fields
      'specialization': specialization,
      'licenseNumber': licenseNumber,
      'workplace': workplace,
      'bio': bio,
      'experienceYears': experienceYears,
      'workAddress': workAddress,
      'workingHours': workingHours,
      'contactLinks': contactLinks,
      // Relational
      'healthRecordIds': healthRecordIds,
      'emergencyContactIds': emergencyContactIds,
      'reminderIds': reminderIds,
      'isProfileComplete': isProfileComplete,
      'isVerified': isVerified,
      'is2FAEnabled': is2FAEnabled,
      // Timestamps
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return UserModel(
        id: id,
        name: map['name'] ?? 'مجهول',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        // Clean local paths from Firestore
        photoUrl: (map['photoUrl'] != null && map['photoUrl'].toString().startsWith('http')) 
            ? map['photoUrl'] 
            : null,
        role: UserRole.values.firstWhere(
          (e) => e.name == map['role'],
          orElse: () => UserRole.patient,
        ),
        specialization: map['specialization'],
        licenseNumber: map['licenseNumber'],
        workplace: map['workplace'],
        bio: map['bio'],
        experienceYears: (map['experienceYears'] as num?)?.toInt(),
        workAddress: map['workAddress'],
        workingHours: map['workingHours'],
        contactLinks: map['contactLinks'],
        healthRecordIds: List<String>.from(map['healthRecordIds'] ?? []),
        emergencyContactIds: List<String>.from(map['emergencyContactIds'] ?? []),
        reminderIds: List<String>.from(map['reminderIds'] ?? []),
        isProfileComplete: map['isProfileComplete'] ?? false,
        isVerified: map['isVerified'] ?? false,
        is2FAEnabled: map['is2FAEnabled'] ?? false,
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'])
            : DateTime.now(),
        updatedAt: map['updatedAt'] != null
            ? DateTime.tryParse(map['updatedAt'])
            : null,
      );
    } catch (e) {
      // Safe fallback to prevent UI crashes on corrupt data
      return UserModel(
        id: id,
        name: 'خطأ - بيانات تالفة',
        email: '',
        phone: '',
        role: UserRole.patient,
        healthRecordIds: [],
        emergencyContactIds: [],
        reminderIds: [],
        createdAt: DateTime.now(),
      );
    }
  }

  // ── Immutable mutation ───────────────────────────────────────────────────────

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    UserRole? role,
    String? specialization,
    String? licenseNumber,
    String? workplace,
    String? bio,
    int? experienceYears,
    String? workAddress,
    String? workingHours,
    String? contactLinks,
    List<String>? healthRecordIds,
    List<String>? emergencyContactIds,
    List<String>? reminderIds,
    bool? isProfileComplete,
    bool? isVerified,
    bool? is2FAEnabled,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      specialization: specialization ?? this.specialization,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      workplace: workplace ?? this.workplace,
      bio: bio ?? this.bio,
      experienceYears: experienceYears ?? this.experienceYears,
      workAddress: workAddress ?? this.workAddress,
      workingHours: workingHours ?? this.workingHours,
      contactLinks: contactLinks ?? this.contactLinks,
      healthRecordIds: healthRecordIds ?? this.healthRecordIds,
      emergencyContactIds: emergencyContactIds ?? this.emergencyContactIds,
      reminderIds: reminderIds ?? this.reminderIds,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      isVerified: isVerified ?? this.isVerified,
      is2FAEnabled: is2FAEnabled ?? this.is2FAEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
