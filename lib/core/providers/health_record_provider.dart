import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/app_logger.dart';
import 'profile_provider.dart';
import '../../features/models/health_record_repository.dart';
import '../../features/models/diagnosis_repository.dart';
import '../../features/models/medication_repository.dart';
import '../../features/models/vaccination_repository.dart';
import '../../features/models/lab_result_repository.dart';
import '../../features/models/imaging_result_repository.dart';
import '../../features/models/visit_repository.dart';
import '../../features/models/allergy_repository.dart';
import '../../features/models/surgery_repository.dart';
import '../../features/models/health_record_model.dart';
import '../../features/models/diagnosis_model.dart';
import '../../features/models/medication_model.dart';
import '../../features/models/vaccination_model.dart';
import '../../features/models/allergy_model.dart';
import '../../features/models/surgery_model.dart';
import '../../features/models/visit_model.dart';
import '../../features/models/lab_result_model.dart';
import '../../features/models/imaging_result_model.dart';

class HealthRecordProvider extends ChangeNotifier {
  final ProfileProvider profileProvider;

  bool _isLoading = false;
  String? _lastFetchedProfileId;
  HealthRecordModel? _currentHealthRecord;
  final List<StreamSubscription> _subscriptions = [];

  // Store records flexibly mapped by section type
  final Map<String, List<Map<String, dynamic>>> _records = {
    'diagnoses': [],
    'medications': [],
    'allergies': [],
    'vaccinations': [],
    'lab_results': [],
    'imaging_results': [],
    'surgeries': [],
    'visits': [],
    'files': [],
    'audit_logs': [],
    'shares': [],
  };

  HealthRecordProvider(this.profileProvider) {
    _checkAndFetchRecords();
  }

  bool get isLoading => _isLoading;
  String? get currentRecordId => _currentHealthRecord?.id;

  /// Updates records when the selected profile changes
  void update(ProfileProvider newProfile) {
    if (newProfile.currentProfile?.id != _lastFetchedProfileId) {
      _checkAndFetchRecords();
    }
  }

  List<Map<String, dynamic>> getRecords(String type) {
    if (type == 'files') {
      List<Map<String, dynamic>> allFiles = [];
      allFiles.addAll(_records['files'] ?? []);
      
      _records.forEach((category, records) {
        if (category == 'files') return;
        
        for (var doc in records) {
          if (doc.containsKey('attachment') && doc['attachment'] != null) {
            final attachment = Map<String, dynamic>.from(doc['attachment'] as Map);
            
            // Set fallback fields for display
            if (!attachment.containsKey('id')) {
              attachment['id'] = 'att_${doc['id']}';
            }
            if (!attachment.containsKey('title') || attachment['title'] == null || attachment['title'].toString().isEmpty) {
              attachment['title'] = 'مرفق - ${doc['title'] ?? category}';
            }
            if (!attachment.containsKey('subtitle') || attachment['subtitle'] == null || attachment['subtitle'].toString().isEmpty) {
              attachment['subtitle'] = doc['date'] ?? doc['subtitle'] ?? '';
            }
            if (!attachment.containsKey('type') || attachment['type'] == null || attachment['type'].toString().isEmpty) {
              attachment['type'] = 'unknown';
            }
            allFiles.add(attachment);
          }
        }
      });
      return allFiles;
    }
    return _records[type] ?? [];
  }

  Map<String, dynamic>? getLatestRecord(String type) {
    final list = _records[type];
    if (list != null && list.isNotEmpty) {
      return list.first;
    }
    return null;
  }

  void addRecord(String type, Map<String, dynamic> record) {
    if (_records.containsKey(type)) {
      _records[type]!.insert(0, record);
      notifyListeners();
    }
  }

  void updateRecord(String type, String id, Map<String, dynamic> updatedRecord) {
    if (_records.containsKey(type)) {
      final index = _records[type]!.indexWhere((r) => r['id'] == id);
      if (index != -1) {
        _records[type]![index] = updatedRecord;
        notifyListeners();
      }
    }
  }

  void deleteRecord(String type, String id) {
    if (_records.containsKey(type)) {
      _records[type]!.removeWhere((r) => r['id'] == id);
      notifyListeners();
    }
  }

  Future<void> addDiagnosis(DiagnosisModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await DiagnosisRepository().create(record);
      if (!_currentHealthRecord!.diagnosisIds.contains(record.id)) {
        _currentHealthRecord!.diagnosisIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['diagnoses']!.insert(0, {
        'id': record.id,
        'title': record.diagnosis,
        'subtitle': record.date.toString().substring(0, 10),
        'status': 'مضافة حديثاً',
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add diagnosis', e, stack);
    }
  }

  Future<void> addMedication(MedicationModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await MedicationRepository().create(record);
      if (!_currentHealthRecord!.medicationIds.contains(record.id)) {
        _currentHealthRecord!.medicationIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['medications']!.insert(0, {
        'id': record.id,
        'title': record.name,
        'subtitle': record.dosage,
        'status': record.frequency,
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add medication', e, stack);
    }
  }

  Future<void> addVaccination(VaccinationModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await VaccinationRepository().create(record);
      if (!_currentHealthRecord!.vaccinationIds.contains(record.id)) {
        _currentHealthRecord!.vaccinationIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['vaccinations']!.insert(0, {
        'id': record.id,
        'title': record.name,
        'subtitle': record.date.toString().substring(0, 10),
        'status': 'مكتمل',
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add vaccination', e, stack);
    }
  }

  Future<void> addAllergy(AllergyModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await AllergyRepository().create(record);
      if (!_currentHealthRecord!.allergyIds.contains(record.id)) {
        _currentHealthRecord!.allergyIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['allergies']!.insert(0, {
        'id': record.id,
        'title': record.allergen,
        'subtitle': record.date.toString().substring(0, 10),
        'type': record.type,
        'severity': record.severity,
        'status': record.severity,
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add allergy', e, stack);
    }
  }

  Future<void> addSurgery(SurgeryModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await SurgeryRepository().create(record);
      if (!_currentHealthRecord!.surgeryIds.contains(record.id)) {
        _currentHealthRecord!.surgeryIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['surgeries']!.insert(0, {
        'id': record.id,
        'title': record.procedure,
        'subtitle': record.date.toString().substring(0, 10),
        'surgeonName': record.surgeon,
        'hospital': record.hospital,
        'status': 'مسجلة',
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add surgery', e, stack);
    }
  }

  Future<void> addVisit(VisitModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await VisitRepository().create(record);
      if (!_currentHealthRecord!.visitIds.contains(record.id)) {
        _currentHealthRecord!.visitIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['visits']!.insert(0, {
        'id': record.id,
        'title': 'زيارة: ${record.doctorName}',
        'subtitle': record.date.toString().substring(0, 10),
        'status': 'مسجلة',
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add visit', e, stack);
    }
  }

  Future<void> addLabResult(LabResultModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await LabResultRepository().create(record);
      if (!_currentHealthRecord!.labResultIds.contains(record.id)) {
        _currentHealthRecord!.labResultIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['lab_results']!.insert(0, {
        'id': record.id,
        'title': record.type,
        'subtitle': record.date.toString().substring(0, 10),
        'status': record.result,
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add lab result', e, stack);
    }
  }

  Future<void> addImagingResult(ImagingResultModel record) async {
    if (_currentHealthRecord == null) return;
    try {
      await ImagingResultRepository().create(record);
      if (!_currentHealthRecord!.imagingResultIds.contains(record.id)) {
        _currentHealthRecord!.imagingResultIds.add(record.id);
        await HealthRecordRepository().update(_currentHealthRecord!);
      }
      _records['imaging_results']!.insert(0, {
        'id': record.id,
        'title': record.type,
        'subtitle': record.date.toString().substring(0, 10),
        'status': record.result,
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add imaging result', e, stack);
    }
  }

  Future<void> _checkAndFetchRecords() async {
    final currentProfileId = profileProvider.currentProfile?.id;
    
    if (currentProfileId == null) {
      _clearData();
      return;
    }

    _lastFetchedProfileId = currentProfileId;
    _isLoading = true;
    notifyListeners();

    try {
      final hrRepo = HealthRecordRepository();
      final healthRecords = await hrRepo.getUserHealthRecords(currentProfileId);
      
      HealthRecordModel hr;
      if (healthRecords.isEmpty) {
        hr = HealthRecordModel(
          id: 'hr_$currentProfileId',
          userId: currentProfileId,
          createdAt: DateTime.now(),
          visitIds: [],
          medicationIds: [],
          vaccinationIds: [],
          labResultIds: [],
          imagingResultIds: [],
          diagnosisIds: [],
          allergyIds: [],
          surgeryIds: [],
          alertIds: [],
        );
        await hrRepo.create(hr);
      } else {
        hr = healthRecords.first;
      }
      
      _currentHealthRecord = hr;

      void listenToCollection(String coll, String key, Map<String, dynamic> Function(QueryDocumentSnapshot) mapper) {
        final sub = FirebaseFirestore.instance.collection(coll)
            .where('healthRecordId', isEqualTo: hr.id)
            .snapshots()
            .listen((snap) {
          _records[key] = snap.docs.map(mapper).toList();
          notifyListeners();
        });
        _subscriptions.add(sub);
      }

      void listenToProfileCollection(String coll, String key, Map<String, dynamic> Function(QueryDocumentSnapshot) mapper) {
        final sub = FirebaseFirestore.instance.collection(coll)
            .where('profileId', isEqualTo: currentProfileId)
            .snapshots()
            .listen((snap) {
          _records[key] = snap.docs.map(mapper).toList();
          notifyListeners();
        });
        _subscriptions.add(sub);
      }

      String safeString(QueryDocumentSnapshot doc, String key, [String fallback = 'بدون عنوان']) {
         try {
           final data = doc.data() as Map<String, dynamic>;
           if (data.containsKey(key) && data[key] != null && data[key].toString().trim().isNotEmpty) {
             return data[key].toString().trim();
           }
         } catch (_) {}
         return fallback;
      }

      String safeDate(QueryDocumentSnapshot doc, {String key1 = 'date', String key2 = 'timestamp'}) {
         try {
           final data = doc.data() as Map<String, dynamic>;
           final val = data.containsKey(key1) ? data[key1] : data[key2];
           if (val != null && val.toString().trim().isNotEmpty) {
              final str = val.toString().trim();
              if (str.length >= 10) return str.substring(0, 10);
              return str;
           }
         } catch (_) {}
         return 'تاريخ غير متوفر';
      }

      // 1. Diagnoses
      listenToCollection('diagnoses', 'diagnoses', (d) => {
        'id': d.id,
        'title': safeString(d, 'diagnosis', 'تشخيص غير مسجل'),
        'subtitle': safeDate(d),
        'status': safeString(d, 'status', 'مستقرة'),
      });

      // 2. Medications
      listenToCollection('medications', 'medications', (m) => {
        'id': m.id,
        'title': safeString(m, 'name', 'دواء غير مسجل'),
        'subtitle': safeString(m, 'dosage', 'لا توجد جرعة'),
        'status': safeString(m, 'frequency', '-'),
      });

      // 3. Vaccinations
      listenToCollection('vaccinations', 'vaccinations', (v) => {
        'id': v.id,
        'title': safeString(v, 'name', 'تطعيم عام'),
        'subtitle': safeDate(v),
        'status': 'مكتمل',
      });

      // 4. Lab Results
      listenToCollection('lab_results', 'lab_results', (l) => {
        'id': l.id,
        'title': safeString(l, 'type', 'تحليل غير معروف'),
        'subtitle': safeDate(l),
        'status': safeString(l, 'result', 'مكتمل'),
      });

      // 5. Imaging Results
      listenToCollection('imaging_results', 'imaging_results', (i) => {
        'id': i.id,
        'title': safeString(i, 'type', 'أشعة غير معروفة'),
        'subtitle': safeDate(i),
        'status': safeString(i, 'result', 'مكتمل'),
      });

      // 6. Visits
      listenToCollection('visits', 'visits', (v) => {
        'id': v.id,
        'title': 'زيارة: ${safeString(v, 'doctorName', 'طبيب غير مسجل')}',
        'subtitle': safeDate(v),
        'status': safeString(v, 'notes', 'لا توجد ملاحظات'),
      });

      // 7. Allergies
      listenToCollection('allergies', 'allergies', (a) => {
        'id': a.id,
        'title': safeString(a, 'allergen', 'حساسية غير محددة'),
        'subtitle': safeDate(a),
        'type': safeString(a, 'type', '-'),
        'severity': safeString(a, 'severity', '-'),
        'symptoms': safeString(a, 'symptoms', '-'),
        'treatment': safeString(a, 'treatment', '-'),
        'notes': safeString(a, 'notes', '-'),
        'status': safeString(a, 'severity', '-'),
      });

      // 8. Surgeries
      listenToCollection('surgeries', 'surgeries', (s) => {
        'id': s.id,
        'title': safeString(s, 'procedure', 'عملية جراحية غير معروفة'),
        'subtitle': safeDate(s),
        'surgeonName': safeString(s, 'surgeon', '-'),
        'hospital': safeString(s, 'hospital', '-'),
        'notes': safeString(s, 'notes', '-'),
        'status': 'مكتملة',
      });

      // 9. Alerts
      listenToCollection('alerts', 'alerts', (a) => {
        'id': a.id,
        'title': safeString(a, 'type', 'تنبيه'),
        'subtitle': safeString(a, 'message', 'لا توجد تفاصيل'),
        'date': safeDate(a),
      });

      // 10. Audit Logs
      listenToProfileCollection('audit_logs', 'audit_logs', (l) => {
        'id': l.id,
        'title': safeString(l, 'title', 'سجل النشاط'),
        'details': safeString(l, 'details', ''),
        'time': safeDate(l, key1: 'time').replaceAll('-', '/'),
        'type': safeString(l, 'type', ''),
      });

      // 11. Shares
      final subShares = FirebaseFirestore.instance.collection('shared_sessions')
          .where('patientId', isEqualTo: currentProfileId)
          .snapshots()
          .listen((snap) {
        _records['shares'] = snap.docs.map((s) => {
          'id': s.id,
          'type': s['shareType'],
          'entity': s['patientId'], // Adjust mapping as necessary for generic UI
          'created_at': DateTime.now(), // Fallbacks
          'expires_at': DateTime.parse(s['expiresAt']),
          'status': 'نشط',
        }).toList();
        notifyListeners();
      });
      _subscriptions.add(subShares);

      // 12. Files
      listenToProfileCollection('medical_files', 'files', (f) => {
        'id': f.id,
        'title': f['title'],
        'subtitle': f['subtitle'],
        'status': f['status'],
        'type': f['type'],
        'url': f['url'],
      });

      AppLogger.info('Fetched real health records for profile: $currentProfileId');
    } catch (e, stack) {
      AppLogger.error('Failed to fetch health records for profile: $currentProfileId', e, stack);
      _clearData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _clearData() {
    _lastFetchedProfileId = null;
    _currentHealthRecord = null;
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _records.forEach((key, list) {
      list.clear();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }
}
