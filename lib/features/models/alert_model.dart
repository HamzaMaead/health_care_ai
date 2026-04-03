

class AlertModel {
  final String id;
  final String healthRecordId;
  final String type;
  final String message;
  final DateTime date;

  AlertModel({
    required this.id,
    required this.healthRecordId,
    required this.type,
    required this.message,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'type': type,
      'message': message,
    };
  }

  factory AlertModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      final dynVal = map['date'] ?? map['timestamp'];
      return AlertModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: dynVal != null
            ? (DateTime.tryParse(dynVal.toString()) ?? DateTime.now())
            : DateTime.now(),
        type: map['type'] ?? 'تنبيه',
        message: map['message'] ?? 'لا توجد رسالة',
      );
    } catch (e) {
      return AlertModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        type: 'تنبيه',
        message: 'لا توجد رسالة',
      );
    }
  }
}
