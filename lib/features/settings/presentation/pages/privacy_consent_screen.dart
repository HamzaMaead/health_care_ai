import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../analytics/providers/ai_insights_provider.dart';
import '../../../../core/services/pdf_export_service.dart';

class PrivacyConsentScreen extends StatefulWidget {
  const PrivacyConsentScreen({super.key});

  @override
  State<PrivacyConsentScreen> createState() => _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends State<PrivacyConsentScreen> {
  bool _isExporting = false;

  Future<void> _exportHealthData() async {
    setState(() => _isExporting = true);
    try {
      final profile = context.read<ProfileProvider>().currentProfile;
      if (profile == null) throw Exception('الملف الشخصي غير موجود');

      final readings = context.read<MeasurementsProvider>().allMeasurements;
      final insights = context.read<AiInsightsProvider>().historicalInsights;

      final pdfService = PdfExportService();
      await pdfService.generatePatientReport(
        profile: profile,
        readings: readings,
        insights: insights,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم تصدير البيانات بنجاح.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ حدث خطأ أثناء التصدير: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: const MainAppBar(
        title: 'الخصوصية والموافقات',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader('إعدادات رؤية البيانات (Data Visibility)'),
          SwitchListTile(
            title: const Text('مشاركة البيانات مع أطبائي المعالجين'),
            subtitle: const Text('السماح للأطباء المعتمدين بعرض سجلك الطبي'),
            value: settings.doctorsAccess,
            activeColor: AppTheme.azureBlue,
            onChanged: (val) => settings.setDoctorsAccess(val),
          ),
          SwitchListTile(
            title: const Text('الوصول في حالات الطوارئ'),
            subtitle: const Text('السماح للمسعفين برؤية ملخص الطوارئ دون الحاجة لموافقة مسبقة'),
            value: settings.emergencyAccess,
            activeColor: AppTheme.emeraldGreen,
            onChanged: (val) => settings.setEmergencyAccess(val),
          ),
          SwitchListTile(
            title: const Text('المشاركة في البحوث الطبية'),
            subtitle: const Text('السماح بمشاركة بياناتك بشكل مجهول الهوية لأغراض البحث العلمي'),
            value: settings.researchAccess,
            activeColor: Colors.purple,
            onChanged: (val) => settings.setResearchAccess(val),
          ),
          
          const Divider(height: 32),
          _buildSectionHeader('الأمان والتشفير (Security & Encryption)'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.azureBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.azureBlue.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lock_outline, color: AppTheme.azureBlue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('تشفير البيانات (AES-256)', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        'جميع بياناتك الصحية والطبية المشفرة محلياً على جهازك باستخدام خوارزميات التشفير المتقدمة المتوافقة مع معايير الأمان (HIPAA / GDPR).',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 32),
          _buildSectionHeader('الموافقات النشطة (Active Consents)'),
          _buildConsentItem('مستشفى مدينة شفاء', 'السجل الطبي الكامل'),
          _buildConsentItem('مختبرات الألفي', 'نتائج التحاليل فقط'),
          
          const Divider(height: 32),
          _buildSectionHeader('إدارة البيانات'),
          ListTile(
            leading: _isExporting 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.download, color: AppTheme.azureBlue),
            title: const Text('تنزيل نسخة من بياناتي الصحية'),
            subtitle: const Text('احصل على ملف PDF يحتوي على ملفك الشخصي وجميع القراءات وسجلك الطبي.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _isExporting ? null : _exportHealthData,
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip, color: AppTheme.subtitleColor),
            title: const Text('الاطلاع على سياسة الخصوصية بالكامل'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {},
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

  Widget _buildConsentItem(String provider, String accessType) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  provider,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                     // Revoke Consent logic
                  },
                  child: const Text('إلغاء الصلاحية', style: TextStyle(color: AppTheme.softCrimson)),
                ),
              ],
            ),
            Text('صلاحية الوصول: $accessType', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
