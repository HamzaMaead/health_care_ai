import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';


class HealthInsightModel {
  final String id;
  final String patientId;
  final String summary;
  final String recommendation;
  final String severityLevel; // 'low', 'medium', 'high', 'critical'
  final DateTime timestamp;

  HealthInsightModel({
    required this.id,
    required this.patientId,
    required this.summary,
    required this.recommendation,
    required this.severityLevel,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'summary': summary,
      'recommendation': recommendation,
      'severity_level': severityLevel,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory HealthInsightModel.fromJson(String id, Map<String, dynamic> json) {
    return HealthInsightModel(
      id: id,
      patientId: json['patientId'] ?? '',
      summary: json['summary'] ?? 'لا يوجد ملخص',
      recommendation: json['recommendation'] ?? 'لا توجد توصيات',
      severityLevel: json['severity_level'] ?? 'low',
      timestamp: () {
        final dynVal = json['timestamp'];
        if (dynVal == null) return DateTime.now();
        if (dynVal is Timestamp) return dynVal.toDate();
        return DateTime.tryParse(dynVal.toString()) ?? DateTime.now();
      }(),
    );
  }

  /// Parses a potentially dirty JSON string from Gemini into a temporary HealthInsightModel
  /// (Doesn't include id, patientId, or timestamp, which the service will provide later)
  static Map<String, dynamic> parseRawGeminiResponse(String rawString) {
    try {
      // Clean up markdown blocks if Gemini returned them
      String cleaned = rawString.trim();
      if (cleaned.startsWith('```json')) {
        cleaned = cleaned.replaceFirst('```json', '');
      } else if (cleaned.startsWith('```')) {
        cleaned = cleaned.replaceFirst('```', '');
      }
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3);
      }
      cleaned = cleaned.trim();

      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      return {
        'summary': 'فشل في قراءة التحليل',
        'recommendation': 'يرجى المحاولة لاحقاً',
        'severity_level': 'low'
      };
    }
  }
}
