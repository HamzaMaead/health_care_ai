import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/providers/settings_provider.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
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
    final settings = context.watch<SettingsProvider>();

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
            value: settings.medicationReminders,
            activeThumbColor: AppTheme.azureBlue,
            onChanged: (val) => settings.setMedicationReminders(val),
          ),
          SwitchListTile(
            title: const Text('تذكيرات القياسات الحيوية'),
            subtitle: const Text('تنبيهات الدوري لقياس السكر والضغط والوزن'),
            value: settings.measurementReminders,
            activeThumbColor: AppTheme.azureBlue,
            onChanged: (val) => settings.setMeasurementReminders(val),
          ),
          SwitchListTile(
            title: const Text('تذكيرات المواعيد الطبية'),
            subtitle: const Text('تنبيهات قبل مواعيد الزيارات للعيادات'),
            value: settings.appointmentReminders,
            activeThumbColor: AppTheme.azureBlue,
            onChanged: (val) => settings.setAppointmentReminders(val),
          ),
          SwitchListTile(
            title: const Text('تنبيهات النتائج غير الطبيعية'),
            subtitle: const Text('تلقي تحذيرات فورية من الذكاء الاصطناعي عند اكتشاف بيانات حرجة'),
            value: settings.abnormalAlerts,
            activeThumbColor: AppTheme.softCrimson,
            onChanged: (val) => settings.setAbnormalAlerts(val),
          ),
          const Divider(height: 32),
          _buildSectionHeader('جدولة التذكيرات العامة'),
          ListTile(
            leading: const Icon(Icons.access_time, color: AppTheme.subtitleColor),
            title: const Text('وقت التذكير اليومي للقياسات'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  settings.dailyReminderTime, 
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.azureBlue, fontWeight: FontWeight.bold)
                ),
                const SizedBox(width: 8),
                const Icon(Icons.edit, size: 16, color: AppTheme.subtitleColor),
              ],
            ),
            onTap: () async {
               final time = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 8, minute: 0),
              );
              if (time != null) {
                final formattedTime = "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
                settings.setDailyReminderTime(formattedTime);
              }
            },
          ),
          ListTile(
             leading: const Icon(Icons.event_repeat, color: AppTheme.subtitleColor),
             title: const Text('تكرار التذكيرات للمقاييس غير المكتملة'),
             trailing: DropdownButton<String>(
               value: settings.reminderFrequency,
               underline: const SizedBox(),
               items: ['يومياً', 'كل 12 ساعة', 'أسبوعياً']
                   .map((String value) => DropdownMenuItem<String>(
                         value: value,
                         child: Text(value),
                       ))
                   .toList(),
               onChanged: (val) {
                 if (val != null) settings.setReminderFrequency(val);
               },
             ),
          ),
          const Divider(height: 32),
          _buildSectionHeader('مدير التنبيهات والأجراس المجدولة'),
          const Text(
            'يمكنك من هنا التحكم بالتنبيهات المجدولة محلياً. إذا كنت ترغب بإلغاء جميع التذكيرات والأجراس المستقبلية المتعلقة بالأدوية أو المواعيد بضغطة زر، يمكنك استخدام الخيار أدناه.',
            style: TextStyle(color: Colors.black54, height: 1.5),
          ),
          const SizedBox(height: 16),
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
