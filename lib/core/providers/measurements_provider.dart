import 'package:flutter/material.dart';
import '../../features/models/biometric_reading_model.dart';
import '../../features/models/biometric_reading_repository.dart';
import 'profile_provider.dart';
import '../utils/app_logger.dart';
import '../../features/analytics/services/gemini_analytics_service.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class MeasurementsProvider extends ChangeNotifier {
  final ProfileProvider profileProvider;
  final BiometricReadingRepository _repository = BiometricReadingRepository();
  final DatabaseService _dbService = DatabaseService();

  bool _isLoading = false;
  String? _lastFetchedProfileId;
  List<BiometricReadingModel> _measurements = [];
  StreamSubscription<QuerySnapshot>? _measurementsSubscription;

  MeasurementsProvider(this.profileProvider) {
    _init();
  }

  bool get isLoading => _isLoading;

  void _init() {
    _checkAndFetchRecords();
  }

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

  /// Returns 'improved', 'declined', or 'stable' based on the last few readings
  String getImprovementStatus(String type) {
    final filtered = _measurements.where((m) => m.type == type).toList();
    filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    if (filtered.length < 2) return 'stable';

    final latest = filtered[0];
    final previous = filtered[1];

    try {
      if (type == 'ضغط الدم') {
        final latestSys = double.tryParse(latest.value.split(' / ')[0]) ?? 0;
        final prevSys = double.tryParse(previous.value.split(' / ')[0]) ?? 0;
        if (latestSys < prevSys && latestSys >= 90) return 'improved';
        if (latestSys > prevSys && latestSys > 140) return 'declined';
      } else if (type == 'السكر') {
        final latestVal = double.tryParse(latest.value.split(' ')[0]) ?? 0;
        final prevVal = double.tryParse(previous.value.split(' ')[0]) ?? 0;
        if (latestVal < prevVal && latestVal >= 70) return 'improved';
        if (latestVal > prevVal && latestVal > 126) return 'declined';
      } else if (type == 'الوزن') {
        final latestVal = double.tryParse(latest.value.split(' ')[0]) ?? 0;
        final prevVal = double.tryParse(previous.value.split(' ')[0]) ?? 0;
        if (latestVal < prevVal) return 'improved'; // Assuming weight loss is improvement
        if (latestVal > prevVal) return 'declined';
      }
    } catch (_) {}

    return 'stable';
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

    // Offline First: Load from SQLite immediately
    final localData = await _dbService.getBiometricReadingsByUser(currentProfileId);
    if (localData.isNotEmpty) {
      _measurements = localData;
      _isLoading = false;
      notifyListeners();
    }

    // Sync from Firestore (Real-time updates)
    _measurementsSubscription = FirebaseFirestore.instance
        .collection('patients')
        .doc(currentProfileId)
        .collection('biometric_readings')
        .snapshots()
        .listen((snapshot) async {
      final fetchedData = snapshot.docs
          .map((doc) => BiometricReadingModel.fromMap(doc.id, doc.data()))
          .toList();
      
      _measurements = fetchedData;
      _isLoading = false;
      notifyListeners();

      // Background: Update SQLite cache
      for (var reading in fetchedData) {
        await _dbService.insertBiometricReading(reading);
      }
    }, onError: (e) {
      AppLogger.error('Failed to stream measurements', e, StackTrace.current);
      if (_measurements.isEmpty) {
        _measurements = [];
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  Future<void> addMeasurement(BiometricReadingModel measurement) async {
    try {
      // Optimistic Update: Add to local state and SQLite first
      _measurements.add(measurement);
      notifyListeners();
      await _dbService.insertBiometricReading(measurement);

      // Persist to Firestore
      await _repository.create(measurement);
      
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
      await _dbService.insertBiometricReading(measurement); // Conflict replace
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
      await _dbService.deleteBiometricReading(id);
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
