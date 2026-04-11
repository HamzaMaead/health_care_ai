import 'package:flutter/material.dart';
import '../../features/models/biometric_reading_model.dart';
import '../../features/models/biometric_reading_repository.dart';
import 'profile_provider.dart';
import '../utils/app_logger.dart';
import '../../features/analytics/services/gemini_analytics_service.dart';
import '../services/notification_service.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class MeasurementsProvider extends ChangeNotifier {
  final ProfileProvider profileProvider;
  final BiometricReadingRepository _repository = BiometricReadingRepository();

  bool _isLoading = false;
  String? _lastFetchedProfileId;
  List<BiometricReadingModel> _measurements = [];
  StreamSubscription<QuerySnapshot>? _measurementsSubscription;

  MeasurementsProvider(this.profileProvider) {
    _checkAndFetchRecords();
  }

  bool get isLoading => _isLoading;

  void update(ProfileProvider newProfile) {
    if (newProfile.currentProfile?.id != _lastFetchedProfileId) {
      _checkAndFetchRecords();
    }
  }

  List<BiometricReadingModel> get allMeasurements {
    final sorted = List<BiometricReadingModel>.from(_measurements);
    sorted.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  BiometricReadingModel? get latestBloodPressure => _getLatestByType('ضغط الدم');
  BiometricReadingModel? get latestSugar => _getLatestByType('السكر');
  BiometricReadingModel? get latestWeight => _getLatestByType('الوزن');
  BiometricReadingModel? get latestTemperature => _getLatestByType('درجة الحرارة');

  BiometricReadingModel? _getLatestByType(String type) {
    try {
      return allMeasurements.firstWhere((element) => element.type == type);
    } catch (e) {
      return null;
    }
  }

  Future<void> _checkAndFetchRecords() async {
    final currentProfileId = profileProvider.currentProfile?.id;
    
    _measurementsSubscription?.cancel();

    if (currentProfileId == null) {
      _measurements = [];
      _lastFetchedProfileId = null;
      notifyListeners();
      return;
    }

    _lastFetchedProfileId = currentProfileId;
    _isLoading = true;
    notifyListeners();

    _measurementsSubscription = FirebaseFirestore.instance
        .collection('patients')
        .doc(currentProfileId)
        .collection('biometric_readings')
        .snapshots()
        .listen((snapshot) {
      _measurements = snapshot.docs
          .map((doc) => BiometricReadingModel.fromMap(doc.id, doc.data()))
          .toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      AppLogger.error('Failed to stream measurements', e, StackTrace.current);
      _measurements = [];
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addMeasurement(BiometricReadingModel measurement) async {
    try {
      await _repository.create(measurement);
      _measurements.add(measurement);
      notifyListeners();
      
      // Trigger instant alert if abnormal
      if (measurement.isAbnormal) {
        NotificationService.showNotification(
          id: measurement.id.hashCode,
          title: 'تنبيه: قراءة غير طبيعية',
          body: 'تم تسجيل قراءة ${measurement.type} غير مستقرة (${measurement.value}). يرجى المتابعة.',
          type: 'health_deterioration',
          extraData: {'measurementId': measurement.id},
        );
      }

      // Trigger AI Analysis for new biometric reading
      final currentProfileId = profileProvider.currentProfile?.id;
      if (currentProfileId != null) {
        GeminiAnalyticsService().triggerAnalysis(currentProfileId);
      }
    } catch (e, stack) {
      AppLogger.error('Failed to add biometric reading', e, stack);  
    }
  }

  Future<void> updateMeasurement(BiometricReadingModel measurement) async {
    try {
      await _repository.update(measurement);
      final index = _measurements.indexWhere((m) => m.id == measurement.id);
      if (index != -1) {
        _measurements[index] = measurement;
        notifyListeners();
      }
    } catch (e, stack) {
      AppLogger.error('Failed to update biometric reading', e, stack);  
    }
  }

  Future<void> deleteMeasurement(String id) async {
    final currentProfileId = profileProvider.currentProfile?.id;
    if (currentProfileId == null) return;
    try {
      await _repository.delete(currentProfileId, id);
      _measurements.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to delete biometric reading', e, stack);  
    }
  }

  @override
  void dispose() {
    _measurementsSubscription?.cancel();
    super.dispose();
  }
}
