import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  // Notification Toggles
  bool _medicationReminders = true;
  bool _measurementReminders = true;
  bool _appointmentReminders = true;
  bool _abnormalAlerts = true;
  bool _isLoading = false;

  Future<void> _cancelAllAlarms() async {
    setState(() => _isLoading = true);
    try {
      await NotificationService().cancelAllReminders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إيقاف جميع التنبيهات المجدولة بنجاح')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حدث خطأ أثناء إيقاف التنبيهات'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'إعدادات الإشعارات',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader('تفعيل الإشعارات والتذكيرات'),
          SwitchListTile(
            title: const Text('تذكيرات الأدوية'),
            subtitle: const Text('تلقي إشعارات في أوقات تناول الأدوية'),
            value: _medicationReminders,
            activeColor: AppTheme.azureBlue,
            onChanged: (val) => setState(() => _medicationReminders = val),
          ),
          SwitchListTile(
            title: const Text('تذكيرات القياسات الحيوية'),
            subtitle: const Text('تنبيهات الدوري لقياس السكر والضغط والوزن'),
            value: _measurementReminders,
            activeColor: AppTheme.azureBlue,
            onChanged: (val) => setState(() => _measurementReminders = val),
          ),
          SwitchListTile(
            title: const Text('تذكيرات المواعيد الطبية'),
            subtitle: const Text('تنبيهات قبل مواعيد الزيارات للعيادات'),
            value: _appointmentReminders,
            activeColor: AppTheme.azureBlue,
            onChanged: (val) => setState(() => _appointmentReminders = val),
          ),
          SwitchListTile(
            title: const Text('تنبيهات النتائج غير الطبيعية'),
            subtitle: const Text('تلقي تحذيرات فورية من الذكاء الاصطناعي عند اكتشاف بيانات حرجة'),
            value: _abnormalAlerts,
            activeColor: AppTheme.softCrimson,
            onChanged: (val) => setState(() => _abnormalAlerts = val),
          ),
          const Divider(height: 32),
          _buildSectionHeader('جدولة التذكيرات العامة'),
          ListTile(
            leading: const Icon(Icons.access_time, color: AppTheme.subtitleColor),
            title: const Text('وقت التذكير اليومي للقياسات'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('08:00 صباحاً', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.azureBlue, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                const Icon(Icons.edit, size: 16, color: AppTheme.subtitleColor),
              ],
            ),
            onTap: () async {
               await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 8, minute: 0),
              );
            },
          ),
          ListTile(
             leading: const Icon(Icons.event_repeat, color: AppTheme.subtitleColor),
             title: const Text('تكرار التذكيرات للمقاييس غير المكتملة'),
             trailing: DropdownButton<String>(
               value: 'يومياً',
               underline: const SizedBox(),
               items: ['يومياً', 'كل 12 ساعة', 'أسبوعياً']
                   .map((String value) => DropdownMenuItem<String>(
                         value: value,
                         child: Text(value),
                       ))
                   .toList(),
               onChanged: (_) {},
             ),
          ),
          const Divider(height: 32),
          _buildSectionHeader('العمليات المتقدمة'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _cancelAllAlarms,
              icon: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.notifications_off),
              label: const Text('إيقاف ومسح جميع التنبيهات النشطة (الطوارئ)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.softCrimson,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
      ),
    );
  }
}
