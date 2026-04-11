import 'package:cloud_firestore/cloud_firestore.dart';

class ImagingResultModel {
  final String id;
  final String healthRecordId;
  final String type;
  final String result;
  final DateTime date;
  final String radiologistName;
  final String notes;
  final String? fileUrl;
  final String? fileType;

  ImagingResultModel({
    required this.id,
    required this.healthRecordId,
    required this.type,
    required this.result,
    required this.date,
    this.radiologistName = '',
    this.notes = '',
    this.fileUrl,
    this.fileType,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'type': type,
      'result': result,
      'radiologistName': radiologistName,
      'notes': notes,
      'fileUrl': fileUrl,
      'fileType': fileType,
    };
  }

  factory ImagingResultModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return ImagingResultModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: () {
          final dynVal = map['date'] ?? map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
        type: map['type'] ?? 'أشعة عامة',
        result: map['result'] ?? 'غير متوفر',
        radiologistName: map['radiologistName'] ?? map['radiologist'] ?? '',
        notes: map['notes'] ?? '',
        fileUrl: map['fileUrl'] ?? map['url'],
        fileType: map['fileType'],
      );
    } catch (e) {
      return ImagingResultModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        type: 'بيانات مشفرة',
        result: '-',
        radiologistName: '',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
