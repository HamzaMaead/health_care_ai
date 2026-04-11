import 'package:flutter/material.dart';
import '../../../../core/services/sharing_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../models/shared_session_model.dart';
import '../../../models/biometric_reading_model.dart';
import '../../../models/health_insight_model.dart';
import '../../../models/medication_model.dart';
import '../../../models/allergy_model.dart';
import '../../../models/lab_result_model.dart';
import '../../../models/vaccination_model.dart';
import '../../../models/surgery_model.dart';
import '../../../models/diagnosis_model.dart';
import '../../../models/visit_model.dart';
import '../../../models/imaging_result_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SharedSessionProvider extends ChangeNotifier {
  final SharingService _sharingService = SharingService();
  
  bool _isLoading = false;
  String? _errorState;
  
  SharedSessionModel? _session;
  List<BiometricReadingModel> _biometrics = [];
  List<HealthInsightModel> _insights = [];
  List<MedicationModel> _medications = [];
  List<AllergyModel> _allergies = [];
  List<LabResultModel> _labResults = [];
  List<VaccinationModel> _vaccinations = [];
  List<SurgeryModel> _surgeries = [];
  List<DiagnosisModel> _diagnoses = [];
  List<VisitModel> _visits = [];
  List<ImagingResultModel> _imagingResults = [];
  List<Map<String, dynamic>> _documents = [];

  bool get isLoading => _isLoading;
  String? get errorState => _errorState;
  SharedSessionModel? get session => _session;
  List<BiometricReadingModel> get biometrics => _biometrics;
  List<HealthInsightModel> get insights => _insights;
  List<MedicationModel> get medications => _medications;
  List<AllergyModel> get allergies => _allergies;
  List<LabResultModel> get labResults => _labResults;
  List<VaccinationModel> get vaccinations => _vaccinations;
  List<SurgeryModel> get surgeries => _surgeries;
  List<DiagnosisModel> get diagnoses => _diagnoses;
  List<VisitModel> get visits => _visits;
  List<ImagingResultModel> get imagingResults => _imagingResults;
  List<Map<String, dynamic>> get documents => _documents;

  /// يُصفَّر حالة المزود قبل جلسة جديدة لمنع ظهور بيانات الجلسة السابقة
  void reset() {
    _isLoading = false;
    _errorState = null;
    _session = null;
    _biometrics = [];
    _insights = [];
    _medications = [];
    _allergies = [];
    _labResults = [];
    _vaccinations = [];
    _surgeries = [];
    _diagnoses = [];
    _visits = [];
    _imagingResults = [];
    _documents = [];
    notifyListeners();
  }

  /// يعرض رسالة خطأ مباشرةً دون الحاجة لتنفيذ أي طلب
  void setError(String message) {
    _isLoading = false;
    _errorState = message;
    notifyListeners();
  }

  Future<void> fetchSessionData(String token) async {
    // 🔄 تصفير البيانات فوراً لمنع ظهور بيانات جلسة قديمة
    reset();

    _isLoading = true;
    _errorState = null;
    notifyListeners();

    try {
      final dataParams = await _sharingService.fetchAndValidateSharedData(token);
      
      if (dataParams == null) {
        // Should not happen — service now throws instead of returning null
        _errorState = 'رابط غير صالح أو انتهت صلاحيته';
      } else {
        _session = dataParams['session'] as SharedSessionModel;

        // ── Safe parsing: use whereType to avoid generic cast failures ─────
        final raw = dataParams;

        final bioDocs   = (raw['biometric_readings'] as List?)?.whereType<QueryDocumentSnapshot>();
        final aiDocs    = (raw['ai_insights']         as List?)?.whereType<QueryDocumentSnapshot>();
        final medDocs   = (raw['medications']          as List?)?.whereType<QueryDocumentSnapshot>();
        final allDocs   = (raw['allergies']            as List?)?.whereType<QueryDocumentSnapshot>();
        final lrDocs    = (raw['lab_results']          as List?)?.whereType<QueryDocumentSnapshot>();
        final vacDocs   = (raw['vaccinations']         as List?)?.whereType<QueryDocumentSnapshot>();
        final surDocs   = (raw['surgeries']            as List?)?.whereType<QueryDocumentSnapshot>();
        final diagDocs  = (raw['diagnoses']            as List?)?.whereType<QueryDocumentSnapshot>();
        final visitDocs = (raw['visits']               as List?)?.whereType<QueryDocumentSnapshot>();
        final imgDocs   = (raw['imaging_results']      as List?)?.whereType<QueryDocumentSnapshot>();
        final docDocs   = (raw['documents']            as List?)?.whereType<QueryDocumentSnapshot>();

        if (bioDocs != null) {
          _biometrics = bioDocs
              .map((d) => BiometricReadingModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
          AppLogger.info('Provider stored ${_biometrics.length} biometrics');
        }
        if (aiDocs != null) {
          _insights = aiDocs
              .map((d) => HealthInsightModel.fromJson(d.id, d.data() as Map<String, dynamic>))
              .toList();
          AppLogger.info('Provider stored ${_insights.length} insights');
        }
        if (medDocs != null) {
          _medications = medDocs
              .map((d) => MedicationModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
          AppLogger.info('Provider stored ${_medications.length} medications');
        }
        if (allDocs != null) {
          _allergies = allDocs
              .map((d) => AllergyModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
          AppLogger.info('Provider stored ${_allergies.length} allergies');
        }
        if (lrDocs != null) {
          _labResults = lrDocs
              .map((d) => LabResultModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
        }
        if (vacDocs != null) {
          _vaccinations = vacDocs
              .map((d) => VaccinationModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
        }
        if (surDocs != null) {
          _surgeries = surDocs
              .map((d) => SurgeryModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
        }
        if (diagDocs != null) {
          _diagnoses = diagDocs
              .map((d) => DiagnosisModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
          AppLogger.info('Provider stored ${_diagnoses.length} diagnoses');
        }
        if (visitDocs != null) {
          _visits = visitDocs
              .map((d) => VisitModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
        }
        if (imgDocs != null) {
          _imagingResults = imgDocs
              .map((d) => ImagingResultModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList();
        }
        if (docDocs != null) {
          _documents = docDocs
              .map((d) => d.data() as Map<String, dynamic>)
              .toList();
        }
      }
    } catch (e) {
      final err = e.toString();
      if (e == 'SESSION_EXPIRED') {
        _errorState = 'انتهت صلاحية الجلسة. الرابط لم يعد صالحاً.';
      } else if (e == 'SESSION_NOT_FOUND') {
        _errorState = 'آسف، لم يتم العثور على الجلسة. الرابط غير صحيح.';
      } else if (e == 'SESSION_REVOKED') {
        _errorState = 'تم إلغاء صلاحية هذا الرابط من قِبل المريض.';
      } else if (err.startsWith('FETCH_ERROR:')) {
        // Surface the real underlying error for easier debugging
        final detail = err.replaceFirst('FETCH_ERROR:', '');
        _errorState = 'تعذّر جلب البيانات:\n$detail';
      } else {
        _errorState = 'حدث خطأ غير متوقع:\n$err';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
