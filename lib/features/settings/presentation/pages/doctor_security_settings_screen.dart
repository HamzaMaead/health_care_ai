import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/services/biometric_service.dart';

class DoctorSecuritySettingsScreen extends StatefulWidget {
  const DoctorSecuritySettingsScreen({super.key});

  @override
  State<DoctorSecuritySettingsScreen> createState() => _DoctorSecuritySettingsScreenState();
}

class _DoctorSecuritySettingsScreenState extends State<DoctorSecuritySettingsScreen> {
  bool _isBiometricSupported = false;
  final BiometricService _biometricService = BiometricService();

  @override
  void initState() {
    super.initState();
    _checkBiometricSupport();
  }

  Future<void> _checkBiometricSupport() async {
    final supported = await _biometricService.isBiometricAvailable();
    if (mounted) {
      setState(() {
        _isBiometricSupported = supported;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: const MainAppBar(
        title: 'إعدادات الأمان الطبي',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader('تغيير كلمة المرور'),
          _buildChangePasswordSection(),
          const Divider(height: 32),
          
          _buildSectionHeader('التحقق بخطوتين (2FA)'),
          SwitchListTile(
            title: const Text('تفعيل التحقق بخطوتين'),
            subtitle: const Text('تلقي رمز تحقق عبر الرسائل القصيرة (SMS) أو البريد الإلكتروني عند تسجيل الدخول لحماية حسابك الطبي'),
            value: user?.is2FAEnabled ?? false,
            activeThumbColor: AppTheme.emeraldGreen,
            onChanged: (val) async {
               await authProvider.set2FAEnabled(val);
            },
          ),
          const Divider(height: 32),
          
          _buildSectionHeader('طرق المصادقة السريعة'),
          SwitchListTile(
            title: const Text('استخدام رمز PIN وقفل التطبيق'),
            value: authProvider.isAppLockEnabled,
            activeThumbColor: AppTheme.emeraldGreen,
            onChanged: (val) async {
               await authProvider.updateAppLockSettings(
                 enabled: val,
                 biometricEnabled: authProvider.isBiometricEnabled,
               );
            },
          ),
          if (_isBiometricSupported)
            SwitchListTile(
              title: const Text('فتح التطبيق بالبصمة / التعرف على الوجه'),
              value: authProvider.isBiometricEnabled,
              activeThumbColor: AppTheme.emeraldGreen,
              onChanged: (val) async {
                 await authProvider.updateAppLockSettings(
                   enabled: authProvider.isAppLockEnabled,
                   biometricEnabled: val,
                 );
              },
            ),
          const Divider(height: 32),
          
          _buildSectionHeader('الأجهزة المرتبطة بحساب العيادة'),
          _buildDeviceItem('عيادة د. خالد الرئيسية (PC)', 'نشط الآن (هذا الجهاز)', Icons.computer, true),
          _buildDeviceItem('iPad Pro 11"', 'نشط آخر مرة: قبل ساعتين', Icons.tablet_mac, false),
          _buildDeviceItem('Samsung Galaxy S24 Ultra', 'نشط آخر مرة: 10 مارس 2025', Icons.smartphone, false),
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

  Widget _buildChangePasswordSection() {
    return Column(
      children: [
        _buildPasswordField('كلمة المرور الحالية'),
        const SizedBox(height: 12),
        _buildPasswordField('كلمة المرور الجديدة'),
        const SizedBox(height: 12),
        _buildPasswordField('تأكيد كلمة المرور الجديدة'),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.emeraldGreen, foregroundColor: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تغيير كلمة المرور بنجاح')),
              );
            },
            child: const Text('تحديث كلمة المرور'),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(String label) {
    return TextField(
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.subtitleColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildDeviceItem(String name, String status, IconData icon, bool isCurrent) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.emeraldGreen, size: 32),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(status, style: TextStyle(color: isCurrent ? AppTheme.emeraldGreen : AppTheme.subtitleColor)),
      trailing: isCurrent
          ? null
          : TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم تسجيل الخروج من $name')),
                );
              },
              child: const Text('تسجيل خروج', style: TextStyle(color: AppTheme.softCrimson)),
            ),
    );
  }
}
