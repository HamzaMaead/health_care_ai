import 'package:cloud_firestore/cloud_firestore.dart';

class LabResultModel {
  final String id;
  final String healthRecordId;
  final String type;
  final String result;
  final DateTime date;
  final String labName;
  final String referenceRange;
  final String notes;
  final String? fileUrl;
  final String? fileType;

  LabResultModel({
    required this.id,
    required this.healthRecordId,
    required this.type,
    required this.result,
    required this.date,
    this.labName = '',
    this.referenceRange = '',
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
      'labName': labName,
      'referenceRange': referenceRange,
      'notes': notes,
      'fileUrl': fileUrl,
      'fileType': fileType,
    };
  }

  factory LabResultModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return LabResultModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: () {
          final dynVal = map['date'] ?? map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
        type: map['type'] ?? 'تحليل عام',
        result: map['result'] ?? 'غير متوفر',
        labName: map['labName'] ?? '',
        referenceRange: map['referenceRange'] ?? '',
        notes: map['notes'] ?? '',
        fileUrl: map['fileUrl'] ?? map['url'],
        fileType: map['fileType'],
      );
    } catch (e) {
      return LabResultModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        type: 'بيانات مشفرة',
        result: '-',
        labName: '',
        referenceRange: '',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
