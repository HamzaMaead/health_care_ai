import 'package:cloud_firestore/cloud_firestore.dart';

class LabResultModel {
  final String id;
  final String healthRecordId;
  final String type;
  final String result;
  final DateTime date;

  LabResultModel({
    required this.id,
    required this.healthRecordId,
    required this.type,
    required this.result,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'type': type,
      'result': result,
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
      );
    } catch (e) {
      return LabResultModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        type: 'بيانات مشفرة',
        result: '-',
      );
    }
  }
}
