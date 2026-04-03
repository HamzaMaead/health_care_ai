import 'package:cloud_firestore/cloud_firestore.dart';

class BiometricReadingModel {
  final String id;
  final String userId;
  final String type; // 'السكر', 'ضغط الدم', 'الوزن', 'درجة الحرارة'
  final String value;
  final bool isAbnormal;
  final String? pulse;
  final String? mealContext;
  final String? measurementMethod;
  final String? notes;
  final DateTime timestamp;

  BiometricReadingModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.value,
    required this.isAbnormal,
    this.pulse,
    this.mealContext,
    this.measurementMethod,
    this.notes,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'value': value,
      'isAbnormal': isAbnormal,
      'pulse': pulse,
      'mealContext': mealContext,
      'measurementMethod': measurementMethod,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory BiometricReadingModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return BiometricReadingModel(
        id: id,
        userId: map['userId'] ?? '',
        type: map['type'] ?? 'قياس',
        value: map['value'] ?? '-',
        isAbnormal: map['isAbnormal'] ?? false,
        pulse: map['pulse'],
        mealContext: map['mealContext'],
        measurementMethod: map['measurementMethod'],
        notes: map['notes'],
        timestamp: () {
          final dynVal = map['timestamp'];
          if (dynVal == null) return DateTime.now();
          if (dynVal is Timestamp) return dynVal.toDate();
          return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
        }(),
      );
    } catch (e) {
      return BiometricReadingModel(
        id: id,
        userId: map['userId'] ?? '',
        type: 'خطأ تشفير',
        value: '--',
        isAbnormal: false,
        timestamp: DateTime.now(),
      );
    }
  }

  dynamic operator [](String key) {
    switch (key) {
      case 'id': return id;
      case 'title': return type == 'السكر' ? 'نسبة السكر' : type;
      case 'isAbnormal': return isAbnormal;
      case 'value': return value;
      case 'type': return type;
      case 'meal_context': return mealContext;
      case 'measurement_method': return measurementMethod;
      case 'pulse': return pulse;
      case 'notes': return notes;
      case 'date': return timestamp.toString().substring(0, 16);
      case 'timestamp': return timestamp;
      default: return null;
    }
  }

  bool containsKey(String key) {
    return this[key] != null;
  }
}
