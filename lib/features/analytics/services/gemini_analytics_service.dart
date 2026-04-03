import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/biometric_reading_model.dart';
import '../../models/prompt_document_model.dart';
import '../../models/health_insight_model.dart';
import '../../../core/utils/app_logger.dart';

class GeminiAnalyticsService {
  static final GeminiAnalyticsService _instance = GeminiAnalyticsService._internal();
  factory GeminiAnalyticsService() => _instance;
  GeminiAnalyticsService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot>? _subscription;
  String? _listeningUserId;

  /// Starts listening to the gemini_prompts collection for the active user
  /// to process raw AI outputs, move them to permanent storage, and clean up.
  void startListening(String userId) {
    if (_listeningUserId == userId) return; // Already listening for this user
    
    stopListening();
    _listeningUserId = userId;
    
    _subscription = _firestore
        .collection('gemini_prompts')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) async {
          
      for (var doc in snapshot.docs) {
        final promptDoc = PromptDocumentModel.fromMap(doc.id, doc.data());

        // Wait until completion and ensure response exists
        if (promptDoc.isCompleted && promptDoc.response != null) {
          await _processAndArchiveInsight(userId, promptDoc);
        } else if (promptDoc.isError) {
          // If the Gemini Extension failed, we still want to clean it up so we don't get stuck
          await _firestore.collection('gemini_prompts').doc(promptDoc.id).delete();
          AppLogger.error('Gemini Extension returned an ERROR state for doc ${promptDoc.id}', null, StackTrace.current);
        }
      }
    }, onError: (e) {
      AppLogger.error('Error listening to gemini_prompts in AnalyticsService', e, StackTrace.current);
    });
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _listeningUserId = null;
  }

  /// Trigger Method: Called when a user adds a new reading
  Future<void> triggerAnalysis(String userId) async {
    try {
      // 1. Fetch last 5 biometric readings for the user
      final snapshot = await _firestore
          .collection('patients')
          .doc(userId)
          .collection('biometric_readings')
          .orderBy('timestamp', descending: true)
          .limit(5)
          .get();

      if (snapshot.docs.isEmpty) return;

      final readings = snapshot.docs
          .map((doc) => BiometricReadingModel.fromMap(doc.id, doc.data()))
          .toList();

      // 2. Format the prompt in Arabic
      final promptString = _buildArabicPrompt(readings);

      // 3. Write to 'gemini_prompts' collection, which triggers the Gemini Extension
      final docRef = _firestore.collection('gemini_prompts').doc();
      final promptDoc = PromptDocumentModel(
        id: docRef.id,
        userId: userId,
        prompt: promptString,
        timestamp: DateTime.now(),
      );

      await docRef.set({
        ...promptDoc.toMap(),
        // Explicitly set processing state if your extension doesn't do it immediately
        'status': {'state': 'PROCESSING'}
      });
      
      AppLogger.info('Triggered Gemini analysis with docId: ${docRef.id}');
    } catch (e, stack) {
      AppLogger.error('Failed to trigger Gemini analysis', e, stack);
    }
  }

  /// Internal Method: Retention Strategy Execution
  Future<void> _processAndArchiveInsight(String patientId, PromptDocumentModel prompt) async {
    try {
      // a) Read and decode the JSON string
      final rawMap = HealthInsightModel.parseRawGeminiResponse(prompt.response!);
      
      // b) Convert into HealthInsightModel
      final insightRef = _firestore.collection('patients').doc(patientId).collection('ai_insights').doc();
      final insight = HealthInsightModel(
        id: insightRef.id,
        patientId: patientId,
        summary: rawMap['summary'] ?? 'لا يوجد',
        recommendation: rawMap['recommendation'] ?? 'لا يوجد',
        severityLevel: rawMap['severity_level'] ?? 'low',
        timestamp: DateTime.now(),
      );

      // c) Save parsed insight locally into patient archive
      await insightRef.set(insight.toJson());

      // d) IMMEDIATELY DELETE raw prompt document from gemini_prompts
      await _firestore.collection('gemini_prompts').doc(prompt.id).delete();
      
      AppLogger.info('Successfully archived AI Insight and deleted raw prompt [${prompt.id}]');
    } catch (e, stack) {
      AppLogger.error('Failed to process and archive AI insight', e, stack);
    }
  }

  String _buildArabicPrompt(List<BiometricReadingModel> readings) {
    StringBuffer sb = StringBuffer();
    sb.writeln('قم بتحليل هذه القراءات الحيوية الأخيرة للمريض وقدم رؤية طبية موجزة باللغة العربية.');
    sb.writeln('قم بصياغة الاستجابة بصيغة JSON صالحة تماماً تحتوي على ثلاثة مفاتيح فقط:');
    sb.writeln('"summary" (نص ملخص الحالة), "recommendation" (نص للتوصيات), و "severity_level" (يجب أن يكون حصرياً واحد من: low, medium, high, critical).');
    sb.writeln('لا تستخدم تنسيق Markdown مثل ```json في النتيجة النهائية، أرجع الـ JSON فقط لا غير.');
    sb.writeln('إليك البيانات:');
    for (var r in readings) {
      sb.writeln('- التاريخ: ${r.timestamp.toIso8601String()}, النوع: ${r.type}, القيمة: ${r.value}, تقييم الجهاز: ${r.isAbnormal ? "غير طبيعي" : "طبيعي"}');
    }
    return sb.toString();
  }
}
