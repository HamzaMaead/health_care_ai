import 'package:cloud_firestore/cloud_firestore.dart';

class DiagnosisModel {
  final String id;
  final String healthRecordId;
  final String diagnosis;
  final String severity; // Acute, Chronic, Moderate
  final String status; // Active, Resolved, Under Evaluation
  final DateTime date;
  final String doctor;
  final String notes;

  DiagnosisModel({
    required this.id,
    required this.healthRecordId,
    required this.diagnosis,
    required this.severity,
    required this.status,
    required this.date,
    required this.doctor,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'diagnosis': diagnosis,
      'severity': severity,
      'status': status,
      'date': date.toIso8601String(),
      'doctor': doctor,
      'notes': notes,
    };
  }

  factory DiagnosisModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return DiagnosisModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        diagnosis: map['diagnosis'] ?? 'تشخيص غير معروف',
        severity: map['severity'] ?? 'غير محددة',
        status: map['status'] ?? 'نشط',
        date: () {
          final dynVal = map['date'] ?? map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
        doctor: map['doctor'] ?? 'غير محدد',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return DiagnosisModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        diagnosis: 'بيانات مشفرة',
        severity: '',
        status: '',
        date: DateTime.now(),
        doctor: 'غير محدد',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
