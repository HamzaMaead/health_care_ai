import 'package:flutter/material.dart';
import '../../../../core/services/sharing_service.dart';
import '../../../models/shared_session_model.dart';
import '../../../models/biometric_reading_model.dart';
import '../../../models/health_insight_model.dart';
import '../../../models/medication_model.dart';
import '../../../models/allergy_model.dart';
import '../../../models/lab_result_model.dart';
import '../../../models/vaccination_model.dart';
import '../../../models/surgery_model.dart';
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
        _errorState = 'رابط غير صالح أو انتهت صلاحيته';
      } else {
        _session = dataParams['session'] as SharedSessionModel;
        
        final bioDocs = dataParams['biometric_readings'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>?;
        if (bioDocs != null) {
          _biometrics = bioDocs.map((doc) => BiometricReadingModel.fromMap(doc.id, doc.data())).toList();
        }

        final aiDocs = dataParams['ai_insights'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>?;
        if (aiDocs != null) {
          _insights = aiDocs.map((doc) => HealthInsightModel.fromJson(doc.id, doc.data())).toList();
        }

        final medDocs = dataParams['medications'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>?;
        if (medDocs != null) {
          _medications = medDocs.map((doc) => MedicationModel.fromMap(doc.id, doc.data())).toList();
        }

        final allDocs = dataParams['allergies'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>?;
        if (allDocs != null) {
          _allergies = allDocs.map((doc) => AllergyModel.fromMap(doc.id, doc.data())).toList();
        }

        final lrDocs = dataParams['lab_results'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>?;
        if (lrDocs != null) {
          _labResults = lrDocs.map((doc) => LabResultModel.fromMap(doc.id, doc.data())).toList();
        }

        final vacDocs = dataParams['vaccinations'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>?;
        if (vacDocs != null) {
          _vaccinations = vacDocs.map((doc) => VaccinationModel.fromMap(doc.id, doc.data())).toList();
        }

        final surDocs = dataParams['surgeries'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>?;
        if (surDocs != null) {
          _surgeries = surDocs.map((doc) => SurgeryModel.fromMap(doc.id, doc.data())).toList();
        }
      }
    } catch (e) {
      if (e == 'SESSION_EXPIRED') {
        _errorState = 'انتهت صلاحية الجلسة. الرابط لم يعد صالحاً.';
      } else if (e == 'SESSION_NOT_FOUND') {
        _errorState = 'آسف، لم يتم العثور على الجلسة. الرابط غير صحيح.';
      } else {
        _errorState = 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
