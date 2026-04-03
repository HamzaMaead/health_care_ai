import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';

class LanguageThemeScreen extends StatefulWidget {
  const LanguageThemeScreen({super.key});

  @override
  State<LanguageThemeScreen> createState() => _LanguageThemeScreenState();
}

class _LanguageThemeScreenState extends State<LanguageThemeScreen> {
  String _selectedLanguage = 'العربية';
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'اللغة والمظهر',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader('لغة التطبيق'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                RadioListTile<String>(
                  title: const Text('العربية (Arabic)'),
                  value: 'العربية',
                  groupValue: _selectedLanguage,
                  activeColor: AppTheme.azureBlue,
                  onChanged: (String? value) {
                    setState(() {
                      _selectedLanguage = value!;
                    });
                  },
                ),
                const Divider(height: 1),
                RadioListTile<String>(
                  title: const Text('English (الإنجليزية)'),
                  value: 'English',
                  groupValue: _selectedLanguage,
                  activeColor: AppTheme.azureBlue,
                  onChanged: (String? value) {
                    setState(() {
                      _selectedLanguage = value!;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('سيتم تطبيق اللغة عند إعادة تشغيل التطبيق.')),
                      );
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('المظهر الأساسي (Theme)'),
          SwitchListTile(
            title: const Text('الوضع الليلي (Dark Mode)'),
            subtitle: const Text('تفعيل الواجهة الداكنة المريحة للعين وتقليل استهلاك البطارية'),
            value: _isDarkMode,
            activeColor: AppTheme.azureBlue,
            secondary: Icon(
              _isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: AppTheme.azureBlue,
            ),
            onChanged: (val) {
              setState(() {
                _isDarkMode = val;
                // Add actual theme toggle logic locally here eventually
              });
            },
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'ملاحظة: سيتم تطبيق بعض الإعدادات الخاصة بالمظهر كجزء من التحديث الشامل لاحقاً.',
              style: TextStyle(color: AppTheme.subtitleColor, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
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
