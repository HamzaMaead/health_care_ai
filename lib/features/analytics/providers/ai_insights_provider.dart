import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/health_insight_model.dart';
import '../services/gemini_analytics_service.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/providers/profile_provider.dart';
import '../../../core/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AiInsightsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ProfileProvider profileProvider;
  
  StreamSubscription<QuerySnapshot>? _insightsSubscription;
  StreamSubscription<QuerySnapshot>? _promptsSubscription;
  
  bool _isAiThinking = false;
  List<HealthInsightModel> _historicalInsights = [];

  bool get isAiThinking => _isAiThinking;
  List<HealthInsightModel> get historicalInsights => _historicalInsights;
  HealthInsightModel? get latestInsight => _historicalInsights.isNotEmpty ? _historicalInsights.first : null;

  AiInsightsProvider(this.profileProvider) {
    _initListeners();
  }

  void update(ProfileProvider newProfile) {
    if (newProfile.currentProfile?.id != profileProvider.currentProfile?.id) {
      _initListeners();
    }
  }

  void _initListeners() {
    _insightsSubscription?.cancel();
    _promptsSubscription?.cancel();

    final userId = profileProvider.currentProfile?.id;
    if (userId == null) {
      _historicalInsights = [];
      _isAiThinking = false;
      GeminiAnalyticsService().stopListening();
      notifyListeners();
      return;
    }

    // 1. Start the Background AI listener service for auto-saving insights
    GeminiAnalyticsService().startListening(userId);

    // 2. Stream historical insights permanently saved in patient archive
    _insightsSubscription = _firestore
        .collection('patients')
        .doc(userId)
        .collection('ai_insights')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      
      final currentTopId = latestInsight?.id;
      
      _historicalInsights = snapshot.docs
          .map((doc) => HealthInsightModel.fromJson(doc.id, doc.data()))
          .toList();

      // Check if a new insight has been added dynamically
      if (_historicalInsights.isNotEmpty && currentTopId != _historicalInsights.first.id) {
        final newInsight = _historicalInsights.first;
        if (newInsight.severityLevel == 'critical' || newInsight.severityLevel == 'high') {
          _triggerLocalNotification(newInsight);
        }
      }
      
      notifyListeners();
    }, onError: (e) {
      AppLogger.error('Error listening to ai_insights', e, StackTrace.current);
    });

    // 3. Stream 'gemini_prompts' solely to deduce 'isAiThinking' state
    // If there's an active prompt document that hasn't been cleaned up by the service, AI is thinking.
    _promptsSubscription = _firestore
        .collection('gemini_prompts')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      
      final thinking = snapshot.docs.isNotEmpty;
      if (_isAiThinking != thinking) {
        _isAiThinking = thinking;
        notifyListeners();
      }
    }, onError: (e) {
      AppLogger.error('Error listening to thinking state via gemini_prompts', e, StackTrace.current);
    });
  }

  Future<void> _triggerLocalNotification(HealthInsightModel insight) async {
    final prefs = await SharedPreferences.getInstance();
    final lastAlertStr = prefs.getString('last_ai_alert_time');
    
    if (lastAlertStr != null) {
      final lastAlertTime = DateTime.parse(lastAlertStr);
      final difference = DateTime.now().difference(lastAlertTime);
      
      // Throttle: Max 1 notification every 24 hours
      if (difference.inHours < 24) {
        AppLogger.info('Throttled AI notification. Last alert was ${difference.inHours} hours ago.');
        return;
      }
    }
    
    await prefs.setString('last_ai_alert_time', DateTime.now().toIso8601String());

    NotificationService.showNotification(
      id: insight.hashCode,
      title: 'تنبيه صحي هام - ذكاء اصطناعي',
      body: insight.recommendation,
      payload: 'ai_insight_${insight.id}',
    );
  }

  @override
  void dispose() {
    _insightsSubscription?.cancel();
    _promptsSubscription?.cancel();
    GeminiAnalyticsService().stopListening();
    super.dispose();
  }
}
