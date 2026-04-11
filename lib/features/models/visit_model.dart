import 'package:cloud_firestore/cloud_firestore.dart';

class VisitModel {
  final String id;
  final String healthRecordId;
  final DateTime date;

  final String doctorName;
  final String? doctorId;
  final String reasonForVisit;
  final String diagnosis;
  final String treatment;
  final String notes;

  VisitModel({
    required this.id,
    required this.healthRecordId,
    required this.date,
    required this.doctorName,
    this.doctorId,
    required this.reasonForVisit,
    required this.diagnosis,
    required this.treatment,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'doctorName': doctorName,
      'doctorId': doctorId,
      'reasonForVisit': reasonForVisit,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'notes': notes,
    };
  }

  factory VisitModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return VisitModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: () {
          final dynVal = map['date'] ?? map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
        doctorName: map['doctorName'] ?? 'طبيب عام',
        doctorId: map['doctorId'],
        reasonForVisit: map['reasonForVisit'] ?? '',
        diagnosis: map['diagnosis'] ?? '',
        treatment: map['treatment'] ?? '',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return VisitModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        doctorName: 'بيانات مشفرة',
        doctorId: null,
        reasonForVisit: '',
        diagnosis: '',
        treatment: '',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
