import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _twoFactorEnabled = false;
  bool _pinEnabled = true;
  bool _biometricEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'إعدادات الأمان',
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
            subtitle: const Text('تلقي رمز تحقق عبر الرسائل القصيرة (SMS) أو البريد الإلكتروني عند تسجيل الدخول'),
            value: _twoFactorEnabled,
            activeColor: AppTheme.azureBlue,
            onChanged: (val) => setState(() => _twoFactorEnabled = val),
          ),
          const Divider(height: 32),
          
          _buildSectionHeader('طرق المصادقة السريعة'),
          SwitchListTile(
            title: const Text('استخدام رمز PIN'),
            value: _pinEnabled,
            activeColor: AppTheme.azureBlue,
            onChanged: (val) => setState(() => _pinEnabled = val),
          ),
          SwitchListTile(
            title: const Text('فتح التطبيق بالبصمة / التعرف على الوجه'),
            value: _biometricEnabled,
            activeColor: AppTheme.azureBlue,
            onChanged: (val) => setState(() => _biometricEnabled = val),
          ),
          const Divider(height: 32),
          
          _buildSectionHeader('الأجهزة المرتبطة بحسابك'),
          _buildDeviceItem('Samsung Galaxy A51', 'نشط الآن (هذا الجهاز)', Icons.smartphone, true),
          _buildDeviceItem('Windows PC (Chrome)', 'نشط آخر مرة: أمس، 10:30 م', Icons.computer, false),
          _buildDeviceItem('iPad Air', 'نشط آخر مرة: 10 مارس 2025', Icons.tablet_mac, false),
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
      leading: Icon(icon, color: AppTheme.azureBlue, size: 32),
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
