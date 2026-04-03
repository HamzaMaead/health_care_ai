import 'package:cloud_firestore/cloud_firestore.dart';

class VisitModel {
  final String id;
  final String healthRecordId;
  final DateTime date;

  /// Display name of the doctor (kept for backward compatibility with existing data).
  final String doctorName;

  /// FK → users (where role == 'doctor').
  /// Null for legacy records created before the chat system existed.
  final String? doctorId;

  final String notes;

  VisitModel({
    required this.id,
    required this.healthRecordId,
    required this.date,
    required this.doctorName,
    this.doctorId,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'doctorName': doctorName,
      'doctorId': doctorId,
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
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return VisitModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        doctorName: 'بيانات مشفرة',
        doctorId: null,
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
