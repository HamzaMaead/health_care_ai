import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationModel {
  final String id;
  final String healthRecordId;
  final String name;
  final String type; // e.g. Antibiotic, Antipyretic
  final String dosage;
  final String frequency;
  final String status; // Active, Completed, Discontinued
  final DateTime? startDate;
  final DateTime? endDate;
  final String doctor;
  final String notes;

  MedicationModel({
    required this.id,
    required this.healthRecordId,
    required this.name,
    required this.type,
    required this.dosage,
    required this.frequency,
    required this.status,
    this.startDate,
    this.endDate,
    required this.doctor,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'name': name,
      'type': type,
      'dosage': dosage,
      'frequency': frequency,
      'status': status,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'doctor': doctor,
      'notes': notes,
    };
  }

  factory MedicationModel.fromMap(String id, Map<String, dynamic> map) {
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      if (val is Timestamp) return val.toDate();
      return DateTime.tryParse(val.toString());
    }

    try {
      return MedicationModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        name: map['name'] ?? 'غير معروف',
        type: map['type'] ?? 'دواء عام',
        dosage: map['dosage'] ?? '-',
        frequency: map['frequency'] ?? '-',
        status: map['status'] ?? 'نشط',
        startDate: parseDate(map['startDate'] ?? map['timestamp']),
        endDate: parseDate(map['endDate']),
        doctor: map['doctor'] ?? map['doctorName'] ?? 'غير محدد',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return MedicationModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        name: 'بيانات مشفرة',
        type: '',
        dosage: '-',
        frequency: '-',
        status: '',
        startDate: null,
        endDate: null,
        doctor: '',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
