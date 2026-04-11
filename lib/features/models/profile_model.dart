
class ProfileModel {
  final String id;
  final String userId;
  final String name; 
  final String relationship; 
  final bool isMain; 
  final String gender;
  final DateTime birthDate;
  final double height;
  final double weight;
  final String bloodType;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool hasOtherConditions;
  final String nationalId;
  final String address;
  final String emergencyName;
  final String emergencyPhone;
  final String? photoUrl; // Added photoUrl

  ProfileModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.relationship,
    this.isMain = false,
    required this.gender,
    required this.birthDate,
    required this.height,
    required this.weight,
    required this.bloodType,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.hasOtherConditions,
    this.nationalId = '',
    this.address = '',
    this.emergencyName = '',
    this.emergencyPhone = '',
    this.photoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'gender': gender,
      'birthDate': birthDate.toIso8601String(),
      'name': name,
      'relationship': relationship,
      'isMain': isMain,
      'height': height,
      'weight': weight,
      'bloodType': bloodType,
      'hasDiabetes': hasDiabetes,
      'hasHypertension': hasHypertension,
      'hasOtherConditions': hasOtherConditions,
      'nationalId': nationalId,
      'address': address,
      'emergencyName': emergencyName,
      'emergencyPhone': emergencyPhone,
      'photoUrl': photoUrl,
    };
  }

  factory ProfileModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return ProfileModel(
        id: id,
        userId: map['userId'] ?? '',
        gender: map['gender'] ?? 'غير محدد',
        birthDate: map['birthDate'] != null ? DateTime.parse(map['birthDate']) : DateTime.now(),
        relationship: map['relationship'] ?? 'شخصي',
        isMain: map['isMain'] ?? false,
        name: map['name'] ?? 'مجهول',
        height: (map['height'] is num) ? map['height'].toDouble() : double.tryParse(map['height']?.toString() ?? '0.0') ?? 0.0,
        weight: (map['weight'] is num) ? map['weight'].toDouble() : double.tryParse(map['weight']?.toString() ?? '0.0') ?? 0.0,
        bloodType: map['bloodType'] ?? 'Unknown',
        hasDiabetes: map['hasDiabetes'] == true || map['hasDiabetes'] == 'true',
        hasHypertension: map['hasHypertension'] == true || map['hasHypertension'] == 'true',
        hasOtherConditions: map['hasOtherConditions'] == true || map['hasOtherConditions'] == 'true',
        nationalId: map['nationalId'] ?? '',
        address: map['address'] ?? '',
        emergencyName: map['emergencyName'] ?? '',
        emergencyPhone: map['emergencyPhone'] ?? '',
        // Clean local paths that might have leaked into Firestore
        photoUrl: (map['photoUrl'] != null && map['photoUrl'].toString().startsWith('http')) 
            ? map['photoUrl'] 
            : null,
      );
    } catch (e) {
      return ProfileModel(
        id: id,
        userId: map['userId'] ?? '',
        name: 'خطأ - بيانات تالفة',
        relationship: 'مجهول',
        isMain: false,
        gender: 'غير محدد',
        birthDate: DateTime.now(),
        height: 0.0,
        weight: 0.0,
        bloodType: 'Unknown',
        hasDiabetes: false,
        hasHypertension: false,
        hasOtherConditions: false,
        nationalId: '',
        address: '',
        emergencyName: '',
        emergencyPhone: '',
        photoUrl: null,
      );
    }
  }

  ProfileModel copyWith({
    String? name,
    String? relationship,
    bool? isMain,
    String? gender,
    DateTime? birthDate,
    double? height,
    double? weight,
    String? bloodType,
    bool? hasDiabetes,
    bool? hasHypertension,
    bool? hasOtherConditions,
    String? nationalId,
    String? address,
    String? emergencyName,
    String? emergencyPhone,
    String? photoUrl,
  }) {
    return ProfileModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      isMain: isMain ?? this.isMain,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      bloodType: bloodType ?? this.bloodType,
      hasDiabetes: hasDiabetes ?? this.hasDiabetes,
      hasHypertension: hasHypertension ?? this.hasHypertension,
      hasOtherConditions: hasOtherConditions ?? this.hasOtherConditions,
      nationalId: nationalId ?? this.nationalId,
      address: address ?? this.address,
      emergencyName: emergencyName ?? this.emergencyName,
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
