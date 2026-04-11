import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/providers/auth_provider.dart';

class DoctorSettingsMenuScreen extends StatelessWidget {
  const DoctorSettingsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'إعدادات الطبيب والخصوصية',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSettingsCategory(
              context,
              'إعدادات الملف الشخصي',
              'إدارة معلوماتك الشخصية، رخصتك الطبية وتفاصيل العمل.',
              Icons.manage_accounts,
              '/doctor_profile_settings',
            ),
            const SizedBox(height: 16),
            _buildSettingsCategory(
              context,
              'إعدادات الأمان',
              'تغيير كلمة المرور وتفعيل المصادقة الثنائية أو البصمة.',
              Icons.lock_outline,
              '/doctor_security_settings',
            ),
            const SizedBox(height: 16),
            _buildSettingsCategory(
              context,
              'الخصوصية والصلاحيات',
              'إدارة المرضى الذين منحوك إذن الوصول لسجلاتهم.',
              Icons.privacy_tip_outlined,
              '/doctor_privacy_settings',
            ),
            const SizedBox(height: 16),
            _buildSettingsCategory(
              context,
              'سجل التدقيق والنشاطات',
              'مراجعة سجل الأنشطة والوصول لسجلات المرضى.',
              Icons.history,
              '/doctor_audit_log',
            ),
            const SizedBox(height: 16),
            _buildSettingsCategory(
              context,
              'المظهر واللغة',
              'تخصيص لغة التطبيق والوضع الليلي/النهاري.',
              Icons.palette_outlined,
              '/settings/language_theme',
            ),
            const SizedBox(height: 16),
            _buildSettingsCategory(
              context,
              'إعدادات الإشعارات',
              'إدارة تنبيهات المرضى والرسائل الجديدة.',
              Icons.notifications_none,
              '/settings/notifications',
            ),
            const SizedBox(height: 16),
            _buildSettingsCategory(
              context,
              'المساعدة والدعم',
              'تواصل مع الدعم الفني أو اطلع على الأسئلة الشائعة.',
              Icons.help_outline,
              '/settings/help_support',
            ),
            const SizedBox(height: 16),
            _buildSettingsCategory(
              context,
              'حول التطبيق',
              'معلومات الإصدار وشروط الاستخدام وسياسة الخصوصية.',
              Icons.info_outline,
              '/settings/about',
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ElevatedButton.icon(
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    context.go('/welcome');
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('تسجيل الخروج'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.softCrimson,
                  foregroundColor: AppTheme.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCategory(BuildContext context, String title, String subtitle, IconData icon, String route) {
    return MedicalCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.1),
          child: Icon(icon, color: AppTheme.azureBlue),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.subtitleColor),
        onTap: () {
          context.push(route);
        },
      ),
    );
  }
}
