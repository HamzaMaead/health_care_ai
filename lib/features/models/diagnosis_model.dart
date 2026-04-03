import 'package:cloud_firestore/cloud_firestore.dart';

class DiagnosisModel {
  final String id;
  final String healthRecordId;
  final String diagnosis;
  final DateTime date;
  final String notes;

  DiagnosisModel({
    required this.id,
    required this.healthRecordId,
    required this.diagnosis,
    required this.date,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'diagnosis': diagnosis,
      'notes': notes,
    };
  }

  factory DiagnosisModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return DiagnosisModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: () {
          final dynVal = map['date'] ?? map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
        diagnosis: map['diagnosis'] ?? 'تشخيص غير معروف',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return DiagnosisModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        diagnosis: 'بيانات مشفرة',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
