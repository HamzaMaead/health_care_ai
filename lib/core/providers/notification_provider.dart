import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';
import '../utils/app_logger.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final String? type; // 'ai_alert', 'health_deterioration', 'reminder', 'chat'
  final Map<String, dynamic>? extraData;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.type,
    this.extraData,
    this.isRead = false,
  });
}

class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [];
  bool _hasUnread = false;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  bool get hasUnread => _hasUnread;

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    _hasUnread = true;
    notifyListeners();
    AppLogger.info('New notification added to provider: ${notification.title}');
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      _checkUnread();
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    _hasUnread = false;
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    _hasUnread = false;
    notifyListeners();
  }

  void _checkUnread() {
    _hasUnread = _notifications.any((n) => !n.isRead);
  }
}
