import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/services/notification_service.dart';

class SettingsNotificationsScreen extends StatefulWidget {
  const SettingsNotificationsScreen({super.key});

  @override
  State<SettingsNotificationsScreen> createState() => _SettingsNotificationsScreenState();
}

class _SettingsNotificationsScreenState extends State<SettingsNotificationsScreen> {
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
      backgroundColor: Colors.white,
      appBar: const MainAppBar(
        title: 'إعدادات الإشعارات',
        hasNotification: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'مدير التنبيهات والأجراس المجدولة',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.azureBlue),
          ),
          const SizedBox(height: 16),
          const Text(
            'يمكنك من هنا التحكم بالتنبيهات المجدولة محلياً. إذا كنت ترغب بإلغاء جميع التذكيرات والأجراس المستقبلية المتعلقة بالأدوية أو المواعيد بضغطة زر، يمكنك استخدام الخيار أدناه.',
            style: TextStyle(color: Colors.black54, height: 1.5),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _cancelAllAlarms,
            icon: _isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.notifications_off),
            label: const Text('إيقاف جميع التنبيهات النشطة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.softCrimson,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}
