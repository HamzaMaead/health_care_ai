

class ProfileModel {
  final String id;
  final String userId;
  final String name; // New field
  final String relationship; // New field
  final bool isMain; // New field
  final String gender;
  final DateTime birthDate;
  final double height;
  final double weight;
  final String bloodType;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool hasOtherConditions;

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
      );
    } catch (e) {
      // In case decryption fails (key changed, manipulated data), provide a safe fallback empty model avoiding UI crashes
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
      );
    }
  }
}
