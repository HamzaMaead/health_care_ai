class ReminderModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isActive;
  final String type;
  final String frequency;
  final Map<String, dynamic>? extraData;

  ReminderModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.isActive,
    required this.type,
    required this.frequency,
    this.extraData,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'dateTime': dateTime.toIso8601String(),
      'isActive': isActive,
      'title': title,
      'description': description,
      'type': type,
      'frequency': frequency,
      'extraData': extraData,
    };
  }

  factory ReminderModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return ReminderModel(
        id: id,
        userId: map['userId'] ?? '',
        dateTime: map['dateTime'] != null
            ? DateTime.parse(map['dateTime'])
            : DateTime.now(),
        isActive: map['isActive'] ?? true,
        title: map['title'] ?? 'تذكير غير معروف',
        description: map['description'] ?? '',
        type: map['type'] ?? 'منوعة',
        frequency: map['frequency'] ?? 'مرة واحدة',
        extraData: map['extraData'] as Map<String, dynamic>?,
      );
    } catch (e) {
      return ReminderModel(
        id: id,
        userId: map['userId'] ?? '',
        dateTime: DateTime.now(),
        isActive: false,
        title: 'تذكير خطأ',
        description: 'حدث خطأ بالبيانات',
        type: 'منوعة',
        frequency: 'مرة واحدة',
        extraData: null,
      );
    }
  }
}
