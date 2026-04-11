import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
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

  /// Trigger Method: Called when medical data changes (Meds, Diagnoses, Biometrics)
  Future<void> triggerAnalysis(String userId) async {
    try {
      AppLogger.info('Starting full Clinical Decision Support (CDS) analysis for user: $userId');

      // 1. Fetch High-Fidelity Clinical Snapshot
      final snapshotData = await _fetchClinicalSnapshot(userId);
      
      if (snapshotData['biometrics'].isEmpty && 
          snapshotData['medications'].isEmpty && 
          snapshotData['diagnoses'].isEmpty) {
        return; // No data to analyze
      }

      // 2. Build Expert clinical prompt in Arabic (Global Standard)
      final promptString = _buildClinicalCDSPrompt(snapshotData);

      // 3. Write to 'gemini_prompts' to trigger the AI Extension
      final docRef = _firestore.collection('gemini_prompts').doc();
      await docRef.set({
        'userId': userId,
        'prompt': promptString,
        'timestamp': DateTime.now(),
        'status': {'state': 'PROCESSING'}
      });
      
      AppLogger.info('Triggered AI Clinical Audit with docId: ${docRef.id}');
    } catch (e, stack) {
      AppLogger.error('Failed to trigger AI clinical analysis', e, stack);
    }
  }

  /// Internal: Gathers all relevant clinical data for the AI context
  Future<Map<String, dynamic>> _fetchClinicalSnapshot(String userId) async {
    final patientRef = _firestore.collection('patients').doc(userId);
    
    // Fetch parallelly using multiple futures
    final results = await Future.wait([
      patientRef.get(), // Profile Data
      patientRef.collection('biometric_readings').orderBy('timestamp', descending: true).limit(10).get(), // Increased limit for trends
      patientRef.collection('medications').where('status', isEqualTo: 'نشط').get(),
      patientRef.collection('diagnoses').get(),
      patientRef.collection('allergies').get(),
    ]);

    return {
      'profile': (results[0] as DocumentSnapshot).data(),
      'biometrics': (results[1] as QuerySnapshot).docs.map((d) => d.data()).toList(),
      'medications': (results[2] as QuerySnapshot).docs.map((d) => d.data()).toList(),
      'diagnoses': (results[3] as QuerySnapshot).docs.map((d) => d.data()).toList(),
      'allergies': (results[4] as QuerySnapshot).docs.map((d) => d.data()).toList(),
    };
  }

  /// Internal: Processes and archives the AI response
  Future<void> _processAndArchiveInsight(String patientId, PromptDocumentModel prompt) async {
    try {
      final rawMap = HealthInsightModel.parseRawGeminiResponse(prompt.response!);
      
      final insightRef = _firestore.collection('patients').doc(patientId).collection('ai_insights').doc();
      final insight = HealthInsightModel(
        id: insightRef.id,
        patientId: patientId,
        summary: rawMap['summary'] ?? 'تحليل طبي جديد',
        recommendation: rawMap['recommendation'] ?? 'يرجى مراجعة السجلات الطبية',
        severityLevel: rawMap['severity_level'] ?? 'low',
        timestamp: DateTime.now(),
      );

      await insightRef.set(insight.toJson());
      await _firestore.collection('gemini_prompts').doc(prompt.id).delete();
      
      AppLogger.info('AI Insight Processed: ${insight.summary} (Level: ${insight.severityLevel})');
    } catch (e, stack) {
      AppLogger.error('Failed to process AI clinical insight', e, stack);
    }
  }

  String _buildClinicalCDSPrompt(Map<String, dynamic> data) {
    final profile = data['profile'] ?? {};
    final birthDate = _parseTimestamp(profile['birthDate']);
    final age = DateTime.now().year - birthDate.year;
    
    StringBuffer sb = StringBuffer();
    sb.writeln('أنت الآن خبير استشاري عالمي في سلامة المرضى ونظام دعم القرار السريري (CDS) وفقاً للمعايير الدولية (مثل بروتوكولات AHA و ADA).');
    sb.writeln('المريض: ${profile['gender'] ?? 'غير محدد'}، العمر: $age سنة.');
    sb.writeln('السجل المزمن: ${profile['bloodType'] ?? 'O+'}, سكر: ${profile['hasDiabetes'] ?? false}, ضغط: ${profile['hasHypertension'] ?? false}.');
    
    sb.writeln('\nقم بمراجعة الملف الطبي التالي بدقة للكشف عن:');
    sb.writeln('1. التداخلات الدوائية (Drug-Drug Interactions).');
    sb.writeln('2. موانع الاستعمال مع الأمراض المزمنة (Drug-Disease Contraindications) بناءً على العمر والحالة.');
    sb.writeln('3. تعارض الأدوية مع الحساسيات المسجلة (Allergy Conflicts).');
    sb.writeln('4. تحليل اتجاهات (Trend Analysis) القياسات الحيوية الأخيرة وملاحظة أي تدهور أو تحسن.');
    sb.writeln('5. تقديم نصائح إرشادية طبية وقائية صارمة.');
    
    sb.writeln('\nيجب أن تكون الاستجابة بصيغة JSON حصراً، وتحتوي على:');
    sb.writeln('"summary" (ملخص دقيق للتحليل والتحذيرات بلغة عربية طبية رصينة), "recommendation" (توصيات طبية واضحة ومحددة), "severity_level" (يجب أن يكون حصرياً واحد من: low, medium, high, critical).');
    sb.writeln('في حال وجود تداخل دوائي مميت أو قياس حيوي كارثي (مثلاً ضغط > 180)، استخدم severity_level: critical فوراً.');
    sb.writeln('أرجع الـ JSON فقط بدون أي نص إضافي.');
    
    sb.writeln('\n--- البيانات الطبية الحالية ---');
    
    sb.writeln('1. الأدوية النشطة الحالية:');
    for (var m in (data['medications'] as List)) {
      final startDate = m['startDate'] != null ? _parseTimestamp(m['startDate']).toString().substring(0, 10) : 'غير محدد';
      sb.writeln('- ${m['name']} (${m['dosage']}, ${m['frequency']}) - تم البدء: $startDate');
    }
    
    sb.writeln('2. التشخيصات المسجلة:');
    for (var d in (data['diagnoses'] as List)) {
      sb.writeln('- ${d['diagnosis']} (الحالة: ${d['status']}, الخطورة: ${d['severity']})');
    }
    
    sb.writeln('3. الحساسيات:');
    for (var a in (data['allergies'] as List)) {
      sb.writeln('- ${a['allergen']} (التفاعل: ${a['symptoms']}, الخطورة: ${a['severity']})');
    }
    
    sb.writeln('4. آخر 10 قراءات حيوية (للتحليل الزمني):');
    for (var r in (data['biometrics'] as List)) {
      final ts = _parseTimestamp(r['timestamp']);
      sb.writeln('- ${r['type']}: ${r['value']} في ${ts.toString().substring(0, 16)} (${(r['isAbnormal'] ?? false) ? "غير طبيعية" : "طبيعية"})');
    }
    
    return sb.toString();
  }

  DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
