import 'package:flutter/material.dart';
import '../../features/models/alert_model.dart';
import '../../features/models/alert_repository.dart';
import 'health_record_provider.dart';
import '../utils/app_logger.dart';

class AlertsProvider extends ChangeNotifier {
  final HealthRecordProvider healthRecordProvider;

  bool _isLoading = false;
  String? _lastFetchedHealthRecordId;
  List<Map<String, dynamic>> _alerts = [];

  AlertsProvider(this.healthRecordProvider) {
    _checkAndFetchAlerts();
  }

  bool get isLoading => _isLoading;

  void update(HealthRecordProvider newProvider) {
    // Determine the current health record id from the data loaded in HealthRecordProvider.
    // It's exposed through profile changes indirectly. We just check if the profile changed.
    final newId = newProvider.profileProvider.currentProfile?.id;
    if (newId != _lastFetchedHealthRecordId) {
       _checkAndFetchAlerts();
    }
  }

  Future<void> _checkAndFetchAlerts() async {
    final profileId = healthRecordProvider.profileProvider.currentProfile?.id;
    if (profileId == null) {
      _alerts.clear();
      _lastFetchedHealthRecordId = null;
      notifyListeners();
      return;
    }

    _lastFetchedHealthRecordId = profileId;
    _isLoading = true;
    notifyListeners();

    try {
      final repo = AlertRepository();
      // Use HealthRecord ID which is conventionally hr_$profileId in our setup
      final hrId = 'hr_$profileId';
      List<AlertModel> userAlerts = await repo.getRecordsForHealthRecord(hrId);
      
      _alerts = userAlerts.map<Map<String, dynamic>>((a) => {
         'id': a.id,
         'title': a.type,
         'date': a.date,
         'severity': 'متوسط', // Default basic severity
         'summary': a.message,
         'explanation': a.message,
         'action': '',
         'isUnread': true,
      }).toList();

      AppLogger.info('Fetched ${userAlerts.length} alerts for $profileId');
    } catch (e, stack) {
      AppLogger.error('Failed to fetch alerts', e, stack);
      _alerts.clear();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> get allAlerts {
    final sorted = List<Map<String, dynamic>>.from(_alerts);
    sorted.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
    return sorted;
  }

  Future<void> addAlert({
    required String title,
    required DateTime date,
    required String severity,
    String? summary,
    String? explanation,
    String? action,
  }) async {
    final profileId = healthRecordProvider.profileProvider.currentProfile?.id;
    if (profileId == null) return;
    
    // Prevent duplicate alert spam: Only allow 1 alert per title per day
    final now = DateTime.now();
    final bool existsToday = _alerts.any((a) {
      try {
        final DateTime aDate = a['date'] is DateTime ? a['date'] : DateTime.parse(a['date'].toString());
        return a['title'] == title && 
               aDate.year == now.year && 
               aDate.month == now.month && 
               aDate.day == now.day;
      } catch (e) {
        return false;
      }
    });

    if (existsToday) {
      AppLogger.info('تم حظر التنبيه المكرر لنفس اليوم: $title');
      return;
    }
    
    final repo = AlertRepository();
    final model = AlertModel(
      id: 'ALR-${DateTime.now().millisecondsSinceEpoch}',
      healthRecordId: 'hr_$profileId',
      type: title,
      message: summary ?? explanation ?? title,
      date: date,
    );

    try {
      await repo.create(model);
      _alerts.add(<String, dynamic>{
        'id': model.id,
        'title': title,
        'date': date,
        'severity': severity, // 'High', 'Medium', 'Low'
        'summary': summary ?? '',
        'explanation': explanation ?? '',
        'action': action ?? '',
        'isUnread': true,
      });
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Add Alert Failed', e, stack);
    }
  }

  void markAsRead(String id) {
    final index = _alerts.indexWhere((a) => a['id'] == id);
    if (index != -1) {
      _alerts[index]['isUnread'] = false;
      notifyListeners();
    }
  }
}
