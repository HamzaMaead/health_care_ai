import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/auth_provider.dart';

class SettingsMenuScreen extends StatelessWidget {
  const SettingsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'الإعدادات والخصوصية',
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        children: [
          _buildProfileHeader(context),
          const Divider(height: 32),
          _buildSettingsGroup(
            context,
            'الحساب والأمان',
            [
              _buildMenuItem(context, 'إعدادات الحساب', Icons.person_outline, '/settings/account'),
              _buildMenuItem(context, 'إعدادات الأمان', Icons.security, '/settings/security'),
            ],
          ),
          const Divider(height: 32),
          _buildSettingsGroup(
            context,
            'البيانات والخصوصية',
            [
              _buildMenuItem(context, 'الخصوصية والموافقات', Icons.privacy_tip_outlined, '/settings/privacy'),
              _buildMenuItem(context, 'سجل النشاطات (Audit Log)', Icons.history, '/settings/audit_log'),
              _buildMenuItem(context, 'النسخ الاحتياطي والمزامنة', Icons.cloud_sync_outlined, '/settings/backup'),
            ],
          ),
          const Divider(height: 32),
          _buildSettingsGroup(
            context,
            'تفضيلات التطبيق',
            [
              _buildMenuItem(context, 'إعدادات الإشعارات', Icons.notifications_none, '/settings/notifications'),
              _buildMenuItem(context, 'اللغة والمظهر', Icons.language, '/settings/language_theme'),
            ],
          ),
          const Divider(height: 32),
          _buildSettingsGroup(
            context,
            'المساعدة والمعلومات',
            [
              _buildMenuItem(context, 'المساعدة والدعم', Icons.help_outline, '/settings/help_support'),
              _buildMenuItem(context, 'حول التطبيق', Icons.info_outline, '/settings/about'),
            ],
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton.icon(
              onPressed: () async {
                // Perform real logout via AuthProvider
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
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final profile = context.watch<ProfileProvider>().currentProfile;
    final name = profile?.name ?? 'قم بتسجيل الدخول';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.1),
            backgroundImage: SafeImage.avatarImage(profile?.photoUrl),
            child: profile?.photoUrl == null || SafeImage.avatarImage(profile?.photoUrl) == null
                ? const Icon(Icons.person, size: 50, color: AppTheme.azureBlue)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 22),
                ),
                Text(
                  'المعلومات الأساسية',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => context.push('/settings/account'),
                  child: Text(
                    'عرض وتعديل الملف الشخصي',
                    style: TextStyle(
                      color: AppTheme.azureBlue,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(BuildContext context, String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.azureBlue,
                ),
          ),
        ),
        ...items,
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, String title, IconData icon, String route) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.subtitleColor),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.subtitleColor, size: 18),
      onTap: () => context.push(route),
    );
  }
}
