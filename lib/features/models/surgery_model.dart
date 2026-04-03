import 'package:cloud_firestore/cloud_firestore.dart';

class SurgeryModel {
  final String id;
  final String healthRecordId;
  final String procedure;
  final DateTime date;
  final String surgeon;
  final String hospital;
  final String notes;

  SurgeryModel({
    required this.id,
    required this.healthRecordId,
    required this.procedure,
    required this.date,
    required this.surgeon,
    required this.hospital,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'procedure': procedure,
      'surgeon': surgeon,
      'hospital': hospital,
      'notes': notes,
    };
  }

  factory SurgeryModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return SurgeryModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: () {
          final dynVal = map['date'] ?? map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
        procedure: map['procedure'] ?? '',
        surgeon: map['surgeon'] ?? '',
        hospital: map['hospital'] ?? '',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return SurgeryModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        procedure: 'خطأ تشفير',
        surgeon: '',
        hospital: '',
        notes: '',
      );
    }
  }
}
