import 'package:cloud_firestore/cloud_firestore.dart';

class VaccinationModel {
  final String id;
  final String healthRecordId;
  final String name;
  final DateTime date;
  final String notes;

  VaccinationModel({
    required this.id,
    required this.healthRecordId,
    required this.name,
    required this.date,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'name': name,
      'notes': notes,
    };
  }

  factory VaccinationModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return VaccinationModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: () {
          final dynVal = map['date'] ?? map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
        name: map['name'] ?? 'تطعيم عام',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return VaccinationModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        name: 'بيانات مشفرة',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
