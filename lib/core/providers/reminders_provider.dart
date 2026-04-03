import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/models/reminder_model.dart';
import '../../features/models/reminder_repository.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';
import 'dart:async';
import 'profile_provider.dart';
import '../utils/app_logger.dart';

class RemindersProvider extends ChangeNotifier {
  final ProfileProvider profileProvider;

  bool _isLoading = false;
  String? _lastFetchedProfileId;
  StreamSubscription<QuerySnapshot>? _subscription;

  List<Map<String, dynamic>> _reminders = [];

  RemindersProvider(this.profileProvider) {
    _checkAndFetchRecords();
  }

  bool get isLoading => _isLoading;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void update(ProfileProvider newProfile) {
    if (newProfile.currentProfile?.id != _lastFetchedProfileId) {
      _checkAndFetchRecords();
    }
  }

  void _checkAndFetchRecords() {
    final currentProfileId = profileProvider.currentProfile?.id;
    if (currentProfileId == null) {
      _reminders.clear();
      _lastFetchedProfileId = null;
      _subscription?.cancel();
      notifyListeners();
      return;
    }

    _lastFetchedProfileId = currentProfileId;
    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    
    // Bind directly to Firestore stream to guarantee UI is 100% in sync with Firebase
    _subscription = FirebaseFirestore.instance
        .collection('reminders')
        .where('userId', isEqualTo: currentProfileId)
        .snapshots()
        .listen((snapshot) async {
      
      final dbService = DatabaseService();
      
      try {
        final List<ReminderModel> userReminders = snapshot.docs.map((doc) {
          final data = doc.data();
          return ReminderModel.fromMap(doc.id, data);
        }).toList();
        
        // Sync to local DB just to keep alarms intact (Try-Catch to prevent Windows UI freezing)
        try {
          for (var record in userReminders) {
            await dbService.insertReminder(record);
          }
        } catch(e){}

        _reminders = userReminders.map((r) {
          IconData icon = Icons.notifications;
          Color color = Colors.blue;

          if (r.type == 'الأدوية') {
            icon = Icons.medication;
            color = Colors.red;
          } else if (r.type == 'المواعيد') {
            icon = Icons.calendar_month;
            color = Colors.orange;
          } else if (r.type == 'القياسات') {
            icon = Icons.water_drop;
            color = const Color(0xFF00B4D8);
          } else if (r.type == 'التحاليل') {
            icon = Icons.science;
            color = Colors.purple;
          } else if (r.type == 'التطعيمات') {
            icon = Icons.vaccines;
            color = Colors.teal;
          }

          final Map<String, dynamic> baseRecord = {
            'id': r.id,
            'title': r.title,
            'subtitle': r.description,
            'time': '${r.dateTime.hour}:${r.dateTime.minute.toString().padLeft(2, '0')}',
            'icon': icon,
            'iconColor': color,
            'type': r.type,
            'status': r.isActive ? 'today' : 'completed', 
            'frequency': r.frequency,
            'date': r.dateTime.toIso8601String(),
            'timestamp': r.dateTime,
          };

          if (r.extraData != null) {
             r.extraData!.forEach((k, v) {
                if (!baseRecord.containsKey(k)) {
                   baseRecord[k] = v;
                }
             });
          }
          return baseRecord;
        }).toList();
        
        bool isFirstLoad = _reminders.isEmpty && userReminders.isNotEmpty;

        // Sort effectively so newest/closest top.
        _reminders.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));
        
        // Single-time sync on first boot load, never on UI streams
        if (isFirstLoad) {
          try {
            await NotificationService().syncActiveReminders(userReminders);
          } catch(e){}
        }

        _isLoading = false;
        notifyListeners();
      } catch (e) {
        AppLogger.error('Error parsing reminders stream', e);
      }
    }, onError: (e) {
      AppLogger.error('Reminders Snapshot Error', e);
      _isLoading = false;
      notifyListeners();
    });
  }

  List<Map<String, dynamic>> get allReminders => _reminders;

  List<Map<String, dynamic>> get upcomingReminders {
    return _reminders.where((r) => getRecordTab(r) == 'upcoming').toList();
  }

  String getRecordTab(Map<String, dynamic> record) {
    if (record['status'] == 'completed') return 'completed';

    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    DateTime recordDate = today;
    if (record['date'] != null) {
      try {
        recordDate = DateTime.parse(record['date']);
      } catch (e) {}
    }

    DateTime recordDay = DateTime(recordDate.year, recordDate.month, recordDate.day);

    // Any reminder for tomorrow or later is 'upcoming'
    if (recordDay.isAfter(today)) {
      return 'upcoming';
    } 
    
    // Any reminder for today (regardless of time) or in the past is 'today'
    return 'today';
  }

  Future<void> addReminder(Map<String, dynamic> reminder) async {
    final currentProfile = profileProvider.currentProfile;
    if (currentProfile == null) throw Exception('الرجاء إنشاء ملف شخصي أولاً والمحاولة مرة أخرى.');
    
    final repo = ReminderRepository();
    final model = ReminderModel(
       id: reminder['id'] ?? FirebaseFirestore.instance.collection('reminders').doc().id,
       userId: currentProfile.id,
       title: reminder['title'] ?? 'بدون عنوان',
       description: reminder['subtitle'] ?? '',
       dateTime: reminder['date'] != null ? DateTime.parse(reminder['date']) : DateTime.now(),
       isActive: true,
       type: reminder['type'] ?? 'منوعة',
       frequency: reminder['frequency'] ?? 'مرة واحدة',
       extraData: reminder,
    );

    try {
       await repo.create(model);
       
       // Optimistic UI Update
       IconData icon = Icons.notifications;
       Color color = Colors.blue;
       if (model.type == 'الأدوية') { icon = Icons.medication; color = Colors.red; }
       else if (model.type == 'المواعيد') { icon = Icons.calendar_month; color = Colors.orange; }
       else if (model.type == 'القياسات') { icon = Icons.water_drop; color = const Color(0xFF00B4D8); }
       else if (model.type == 'التحاليل') { icon = Icons.science; color = Colors.purple; }
       else if (model.type == 'التطعيمات') { icon = Icons.vaccines; color = Colors.teal; }

       final Map<String, dynamic> newLocalRecord = {
         'id': model.id,
         'title': model.title,
         'subtitle': model.description,
         'time': '${model.dateTime.hour}:${model.dateTime.minute.toString().padLeft(2, '0')}',
         'icon': icon,
         'iconColor': color,
         'type': model.type,
         'status': 'today',
         'frequency': model.frequency,
         'date': model.dateTime.toIso8601String(),
         'timestamp': model.dateTime,
       };
       if (model.extraData != null) {
         model.extraData!.forEach((k, v) {
            if (!newLocalRecord.containsKey(k)) newLocalRecord[k] = v;
         });
       }

       _reminders.insert(0, newLocalRecord);
       notifyListeners();

       if (model.isActive) {
          if (model.type == 'الأدوية' && model.frequency != 'مرة واحدة') {
            await NotificationService().scheduleRepeatingMedication(model);
          } else {
            await NotificationService().scheduleReminder(model);
          }
       }
    } catch (e, stack) {
       AppLogger.error('Add Reminder Failed', e, stack);
       rethrow;
    }
  }

  Future<void> updateReminder(Map<String, dynamic> reminder) async {
    final currentProfile = profileProvider.currentProfile;
    if (currentProfile == null) throw Exception('الملف الشخصي غير متوفر');
    
    final repo = ReminderRepository();
    final model = ReminderModel(
        id: reminder['id'],
        userId: currentProfile.id,
        title: reminder['title'] ?? '',
        description: reminder['subtitle'] ?? '',
        dateTime: reminder['date'] != null ? DateTime.parse(reminder['date']) : DateTime.now(),
        isActive: reminder['status'] != 'completed',
        type: reminder['type'] ?? 'منوعة',
        frequency: reminder['frequency'] ?? 'مرة واحدة',
        extraData: reminder,
    );
    try {
        await repo.update(model);
        
        // Optimistic Update
        final existingIndex = _reminders.indexWhere((element) => element['id'] == model.id);
        if (existingIndex != -1) {
          final Map<String, dynamic> updatedMap = Map<String, dynamic>.from(_reminders[existingIndex]);
          updatedMap['title'] = model.title;
          updatedMap['subtitle'] = model.description;
          updatedMap['time'] = '${model.dateTime.hour}:${model.dateTime.minute.toString().padLeft(2, '0')}';
          updatedMap['type'] = model.type;
          updatedMap['status'] = model.isActive ? 'today' : 'completed';
          updatedMap['frequency'] = model.frequency;
          updatedMap['date'] = model.dateTime.toIso8601String();
          updatedMap['timestamp'] = model.dateTime;
          
          if (model.extraData != null) {
            model.extraData!.forEach((k, v) {
               updatedMap[k] = v;
            });
          }
          _reminders[existingIndex] = updatedMap;
          notifyListeners();
        }

        if (model.isActive) {
          if (model.type == 'الأدوية' && model.frequency != 'مرة واحدة') {
            await NotificationService().scheduleRepeatingMedication(model);
          } else {
            await NotificationService().scheduleReminder(model);
          }
        } else {
          await NotificationService().cancelReminder(model.id);
        }
    } catch (e, stack) {
        AppLogger.error('Update Reminder Failed', e, stack);
        rethrow;
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
       final currentProfile = profileProvider.currentProfile;
       // Optimistic update
       _reminders.removeWhere((r) => r['id'] == id);
       notifyListeners();

       await ReminderRepository().delete(id, userId: currentProfile?.id);
       await NotificationService().cancelReminder(id);
    } catch (e, stack) {
       AppLogger.error('Delete Reminder Failed', e, stack);
       rethrow;
    }
  }

  Future<void> toggleCompleted(String id) async {
    try {
        final repo = ReminderRepository();
        final model = await repo.get(id);
        if (model != null) {
            final updatedModel = ReminderModel(
                id: model.id,
                userId: model.userId,
                title: model.title,
                description: model.description,
                dateTime: model.dateTime,
                isActive: !model.isActive, // toggle
                type: model.type,
                frequency: model.frequency,
            );
            await repo.update(updatedModel);
            
            if (updatedModel.isActive) {
              if (updatedModel.type == 'الأدوية' && updatedModel.frequency != 'مرة واحدة') {
                await NotificationService().scheduleRepeatingMedication(updatedModel);
              } else {
                await NotificationService().scheduleReminder(updatedModel);
              }
            } else {
              await NotificationService().cancelReminder(updatedModel.id);
            }
        }
    } catch (e, stack) {
        AppLogger.error('Toggle Reminder Failed', e, stack);
    }
  }
}
