import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/models/health_insight_model.dart';
import 'health_record_provider.dart';
import '../utils/app_logger.dart';
import '../services/notification_service.dart';

class AIAlertProvider extends ChangeNotifier {
  final HealthRecordProvider healthRecordProvider;
  StreamSubscription<QuerySnapshot>? _subscription;
  String? _lastListeningUserId;

  HealthInsightModel? _latestPendingAlert;
  HealthInsightModel? get latestPendingAlert => _latestPendingAlert;

  AIAlertProvider(this.healthRecordProvider) {
    _initListener();
  }

  void update(HealthRecordProvider newProvider) {
    final newUserId = newProvider.profileProvider.currentProfile?.id;
    if (newUserId != _lastListeningUserId) {
      _initListener();
    }
  }

  void _initListener() {
    final userId = healthRecordProvider.profileProvider.currentProfile?.id;
    if (userId == null) {
      _subscription?.cancel();
      _subscription = null;
      _lastListeningUserId = null;
      return;
    }

    if (_lastListeningUserId == userId) return;
    _lastListeningUserId = userId;

    _subscription?.cancel();
    _subscription = FirebaseFirestore.instance
        .collection('patients')
        .doc(userId)
        .collection('ai_insights')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        final insight = HealthInsightModel.fromJson(doc.id, doc.data());
        
        // Only trigger global alert for High or Critical severity
        // and ensure it's a "fresh" alert (from the last 5 minutes)
        if ((insight.severityLevel == 'high' || insight.severityLevel == 'critical') &&
            insight.timestamp.isAfter(DateTime.now().subtract(const Duration(minutes: 5)))) {
          
          _showGlobalAlert(insight);
        }
      }
    }, onError: (e) {
      AppLogger.error('AIAlertProvider snapshot listener error', e);
    });
  }

  void _showGlobalAlert(HealthInsightModel insight) {
    // If the alert is already the same as the pending one, don't re-trigger
    if (_latestPendingAlert?.id == insight.id) return;

    _latestPendingAlert = insight;
    notifyListeners();
    AppLogger.info('🔥 GLOBAL AI ALERT TRIGGERED: ${insight.summary}');

    // Also show System Notification for max visibility
    NotificationService.showNotification(
      id: insight.id.hashCode.abs(),
      title: 'تنبيه طبي عاجل',
      body: insight.summary,
      payload: 'ai_alert:${insight.id}',
    );
  }

  void clearAlert() {
    _latestPendingAlert = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
