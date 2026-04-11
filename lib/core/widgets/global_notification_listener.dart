import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../services/notification_service.dart';
import '../providers/notification_provider.dart';
import '../utils/app_logger.dart';

class GlobalNotificationListener extends StatefulWidget {
  final Widget child;

  const GlobalNotificationListener({super.key, required this.child});

  @override
  State<GlobalNotificationListener> createState() => _GlobalNotificationListenerState();
}

class _GlobalNotificationListenerState extends State<GlobalNotificationListener> {
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _setupNotificationListener();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _setupNotificationListener() {
    final notificationService = NotificationService();
    
    // Connect service stream to provider
    _subscription = notificationService.notificationStream.listen((AppNotificationData data) {
      if (!mounted) return;
      
      final provider = context.read<NotificationProvider>();
      
      final notification = AppNotification(
        id: data.id,
        title: data.title,
        body: data.body,
        timestamp: DateTime.now(),
        type: data.type,
        extraData: data.extraData,
      );
      
      provider.addNotification(notification);
      AppLogger.info('Notification added to provider from Service: ${notification.title}');
    });

    notificationService.onLocalNotificationTapped = (NotificationResponse response) {
      if (!mounted) return;
      final provider = context.read<NotificationProvider>();
      provider.markAllAsRead();
    };
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
