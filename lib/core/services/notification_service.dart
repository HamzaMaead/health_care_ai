import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:typed_data';
import 'dart:io';
import '../../features/models/reminder_model.dart';
import '../utils/app_logger.dart';

// Top-level background handler required by Firebase Messaging
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized (if not already)
  // await Firebase.initializeApp(); // Typically already done in main
  AppLogger.info('Handling a background message: ${message.messageId}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // Stream for all incoming notifications (FCM + Local)
  final StreamController<AppNotificationData> _notificationStreamController =
      StreamController<AppNotificationData>.broadcast();
  Stream<AppNotificationData> get notificationStream => _notificationStreamController.stream;

  Function(NotificationResponse)? onLocalNotificationTapped;

  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Riyadh')); 

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        AppLogger.info('Notification tapped with payload: ${response.payload}');
        if (response.payload != null) {
          cancelInsistentAlarm(response.payload!);
        }
        
        if (onLocalNotificationTapped != null) {
          onLocalNotificationTapped!(response);
        }
      },
    );

    // ── FCM Setup (Only on Mobile) ──────────────────────────────────────────
    if (Platform.isAndroid || Platform.isIOS) {
      await _setupFCM();
    }

    // SAFETY FLUSH
    await _flutterLocalNotificationsPlugin.cancelAll();

    await _requestPermissions();
  }

  Future<void> _setupFCM() async {
    // Background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      AppLogger.info('FCM Message received in foreground: ${message.notification?.title}');
      
      final data = AppNotificationData(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ?? 'تنبيه جديد',
        body: message.notification?.body ?? '',
        type: message.data['type'] ?? 'fcm',
        extraData: message.data,
      );
      
      _notificationStreamController.add(data);

      if (Platform.isAndroid) {
        _showForegroundFCM(message);
      }
    });

    // When app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      AppLogger.info('App opened via FCM notification: ${message.data}');
    });

    // Get FCM Token
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        String? token = await _fcm.getToken();
        AppLogger.info('FCM Token: $token');
      }
    } catch (e) {
      AppLogger.warning('FCM token retrieval failed (This is expected on non-mobile platforms or if native linking is pending): $e');
    }
  }

  Future<void> _showForegroundFCM(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await showNotification(
      id: notification.hashCode,
      title: notification.title ?? 'تنبيه جديد',
      body: notification.body ?? '',
      payload: message.data.toString(),
    );
  }

  Future<void> _requestPermissions() async {
    // Local notifications permissions
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }

    // FCM permissions
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    AppLogger.info('User granted FCM permission: ${settings.authorizationStatus}');
  }

  int _generateHashId(String id) {
    // Generate a unique positive integer from string ID for the notification ID
    return id.hashCode.abs();
  }

  Future<void> syncActiveReminders(List<ReminderModel> reminders) async {
    for (var reminder in reminders) {
      if (reminder.isActive && reminder.dateTime.isAfter(DateTime.now())) {
        if (reminder.type == 'الأدوية' && reminder.frequency != 'مرة واحدة') {
          await scheduleRepeatingMedication(reminder);
        } else {
          await scheduleReminder(reminder);
        }
      }
    }
    AppLogger.info('Successfully securely re-synced ${reminders.length} active alarms without loop.');
  }

  Future<void> scheduleReminder(ReminderModel reminder) async {
    if (!reminder.isActive) return; // Don't schedule inactive reminders

    // Make sure date is in the future
    if (reminder.dateTime.isBefore(DateTime.now())) {
      AppLogger.info('Reminder date is in the past, skipping scheduling: ${reminder.title}');
      return;
    }

    try {
      final int notificationId = _generateHashId(reminder.id);
      final scheduledDate = tz.TZDateTime.from(reminder.dateTime, tz.local);

      String detailedBody = reminder.description;
      if (reminder.extraData != null) {
        final d = reminder.extraData!;
        List<String> details = [];
        if (d['rawTitle'] != null && d['rawTitle'].toString().isNotEmpty && reminder.type == 'الأدوية') {
           details.add('الدواء: ${d['rawTitle']}');
        }
        if (d['doctorName'] != null && d['doctorName'].toString().isNotEmpty) {
           details.add('الطبيب: ${d['doctorName']}');
        }
        if (d['clinicName'] != null && d['clinicName'].toString().isNotEmpty) {
           details.add('العيادة: ${d['clinicName']}');
        }
        if (d['dose'] != null && d['dose'].toString().isNotEmpty) {
           details.add('الجرعة: ${d['dose']}');
        }
        if (d['measurementType'] != null && d['measurementType'].toString().isNotEmpty) {
           details.add('النوع: ${d['measurementType']}');
        }
        if (d['testName'] != null && d['testName'].toString().isNotEmpty) {
           details.add('الفحص: ${d['testName']}');
        }
        if (d['labName'] != null && d['labName'].toString().isNotEmpty) {
           details.add('المختبر: ${d['labName']}');
        }
        if (d['vaccineName'] != null && d['vaccineName'].toString().isNotEmpty) {
           details.add('التطعيم: ${d['vaccineName']}');
        }

        if (details.isNotEmpty) {
           detailedBody = detailedBody.isNotEmpty ? '$detailedBody\n${details.join(' | ')}' : details.join(' | ');
        }
      }
      if (detailedBody.isEmpty) {
        detailedBody = 'حان موعدك الآن، يُرجى مراجعة التطبيق.';
      }

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'healthcare_reminders_channel_v3', // Changed ID to register new sound
        'التذكيرات',
        channelDescription: 'قناة التذكيرات الطبية والمواعيد',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: UriAndroidNotificationSound('content://settings/system/notification_sound'), // Standard message sound
        enableLights: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );

      const NotificationDetails platformChannelSpecifics =
          NotificationDetails(android: androidPlatformChannelSpecifics);

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: notificationId,
        title: reminder.title,
        body: detailedBody,
        scheduledDate: scheduledDate,
        notificationDetails: platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: reminder.id,
      );

      // Schedule the intense 1-minute delayed insistent alarm
      final int alarmId = _generateHashId('${reminder.id}_insistent');
      final alarmScheduledDate = scheduledDate.add(const Duration(minutes: 1));

      final AndroidNotificationDetails insistentChannelSpecifics =
          AndroidNotificationDetails(
        'healthcare_insistent_alarms_channel_v3', // Changed ID
        'تنبيهات طارئة مستمرة',
        channelDescription: 'تنبيهات ترن باستمرار في حال عدم القراءة',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: UriAndroidNotificationSound('content://settings/system/ringtone'), // Ringtone sound
        enableLights: true,
        enableVibration: true,
        fullScreenIntent: true,
        additionalFlags: Int32List.fromList(<int>[4]), // FLAG_INSISTENT
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: alarmId,
        title: 'عاجل: ${reminder.title}',
        body: detailedBody,
        scheduledDate: alarmScheduledDate,
        notificationDetails: NotificationDetails(android: insistentChannelSpecifics),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: reminder.id,
      );

      AppLogger.info('Scheduled notification [ID: $notificationId] and insistent alarm at $alarmScheduledDate');
    } catch (e, stack) {
      AppLogger.error('Failed to schedule notification', e, stack);
    }
  }

  Future<void> scheduleRepeatingMedication(ReminderModel reminder) async {
    if (!reminder.isActive) return;

    try {
      final int notificationId = _generateHashId('${reminder.id}_repeat');
      final scheduledDate = tz.TZDateTime.from(reminder.dateTime, tz.local);

      // Ensures the initial alarm triggers either today at that time or tomorrow
      tz.TZDateTime firstScheduledDate = scheduledDate;
      if (firstScheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
        firstScheduledDate = firstScheduledDate.add(const Duration(days: 1));
      }

      String detailedBody = 'حان موعد دوائك. ${reminder.description}';
      if (reminder.extraData != null && reminder.extraData!['rawTitle'] != null) {
        detailedBody = 'حان موعد تعاطي دواء: ${reminder.extraData!['rawTitle']}';
      }

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'healthcare_meds_channel',
        'تنبيهات الأدوية اليومية',
        channelDescription: 'تنبيهات مستمرة لجرعات الدواء',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableLights: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.alarm,
      );

      const NotificationDetails platformChannelSpecifics =
          NotificationDetails(android: androidPlatformChannelSpecifics);

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: notificationId,
        title: 'تذكير بالدواء: ${reminder.title}',
        body: detailedBody,
        scheduledDate: firstScheduledDate,
        notificationDetails: platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: reminder.id,
        matchDateTimeComponents: DateTimeComponents.time, // This triggers repeating mode daily
      );

      AppLogger.info('Scheduled Daily Repeating Meds [ID: $notificationId] starting at $firstScheduledDate');
    } catch (e, stack) {
      AppLogger.error('Failed to schedule repeating medication', e, stack);
    }
  }

  Future<void> cancelInsistentAlarm(String id) async {
    try {
      final int alarmId = _generateHashId('${id}_insistent');
      await _flutterLocalNotificationsPlugin.cancel(id: alarmId);
      AppLogger.info('Canceled insistent alarm [ID: $alarmId]');
    } catch (e, stack) {
      AppLogger.error('Failed to cancel insistent alarm', e, stack);
    }
  }

  Future<void> cancelReminder(String id) async {
    try {
      final int notificationId = _generateHashId(id);
      final int alarmId = _generateHashId('${id}_insistent');
      await _flutterLocalNotificationsPlugin.cancel(id: notificationId);
      await _flutterLocalNotificationsPlugin.cancel(id: alarmId);
      AppLogger.info('Canceled notification and alarm for [ID: $id]');
    } catch (e, stack) {
      AppLogger.error('Failed to cancel notification/alarm', e, stack);
    }
  }

  Future<void> cancelAllReminders() async {
    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
      AppLogger.info('Canceled all notifications');
    } catch (e, stack) {
      AppLogger.error('Failed to cancel all notifications', e, stack);
    }
  }

  /// Shows a generic instant notification (used by AiInsightsProvider and others).
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? type,
    String? payload,
    Map<String, dynamic>? extraData,
  }) async {
    try {
      // Also add to stream for UI update
      _instance._notificationStreamController.add(AppNotificationData(
        id: id.toString(),
        title: title,
        body: body,
        type: type ?? 'local',
        extraData: extraData,
      ));

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'healthcare_alerts_channel',
        'تنبيهات فورية',
        channelDescription: 'تنبيهات الذكاء الاصطناعي والتنبيهات المباشرة',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableLights: true,
        enableVibration: true,
      );

      const NotificationDetails platformChannelSpecifics =
          NotificationDetails(android: androidPlatformChannelSpecifics);

      await _instance._flutterLocalNotificationsPlugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: platformChannelSpecifics,
        payload: payload,
      );
    } catch (e, stack) {
      AppLogger.error('Failed to show basic notification', e, stack);
    }
  }

  /// Shows an instant chat message notification.
  static Future<void> showChatNotification({
    required String sessionId,
    required String senderName,
    required String messageText,
  }) async {
    try {
      final int notificationId = sessionId.hashCode.abs() % 100000;

      // Add to stream
      _instance._notificationStreamController.add(AppNotificationData(
        id: notificationId.toString(),
        title: senderName,
        body: messageText,
        type: 'chat',
        extraData: {'sessionId': sessionId},
      ));

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'healthcare_chat_channel_v2', // Bumped version to ensure Importance update
        'رسائل الاستشارة',
        channelDescription: 'إشعارات رسائل المحادثة مع الطبيب / المريض',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        groupKey: 'chat_$sessionId',
        setAsGroupSummary: false,
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(messageText),
        category: AndroidNotificationCategory.message,
        audioAttributesUsage: AudioAttributesUsage.notification,
      );

      final NotificationDetails details =
          NotificationDetails(android: androidDetails);

      await _instance._flutterLocalNotificationsPlugin.show(
        id: notificationId,
        title: senderName,
        body: messageText,
        notificationDetails: details,
        payload: 'chat:$sessionId',
      );

      AppLogger.info('Chat notification shown for session: $sessionId');
    } catch (e, stack) {
      AppLogger.error('Failed to show chat notification', e, stack);
    }
  }
}

class AppNotificationData {
  final String id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? extraData;

  AppNotificationData({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.extraData,
  });
}

