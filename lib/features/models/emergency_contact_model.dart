

class EmergencyContactModel {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String relation;

  EmergencyContactModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.relation,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'phone': phone,
      'relation': relation,
    };
  }

  factory EmergencyContactModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return EmergencyContactModel(
        id: id,
        userId: map['userId'] ?? '',
        name: map['name'] ?? 'غير محدد',
        phone: map['phone'] ?? 'غير محدد',
        relation: map['relation'] ?? 'غير محدد',
      );
    } catch (e) {
      return EmergencyContactModel(
        id: id,
        userId: map['userId'] ?? '',
        name: 'جهة اتصال مشفرة',
        phone: '-',
        relation: '-',
      );
    }
  }
}
