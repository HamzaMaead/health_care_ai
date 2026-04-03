import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'المساعدة والدعم',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader(context, 'الأسئلة الشائعة (FAQ)'),
          _buildFaqItem('كيف يمكنني إضافة قراءة طبية جديدة للضغط؟', 'من خلال لوحة التحكم الرئيسية اضغط على إضافة قراءة، ثم اختر النوع، وادخل البيانات واحفظها.'),
          _buildFaqItem('كيف أشارك بياناتي مع طبيب جديد؟', 'من إعدادات الخصوصية، انتقل إلى الموافقات النشطة وأضف كود الطبيب لمشاركة البيانات التي تقررها.'),
          _buildFaqItem('الذكاء الاصطناعي عرض تنبيه خطر، ماذا أفعل؟', 'يقوم الذكاء الاصطناعي بمراقبة تغييراتك وإرسال إنذار في حالة الشذوذ، يرجى مراجعة طبيبك المختص على الفور وعرض التقرير.'),
          const Divider(height: 48),
          
          _buildSectionHeader(context, 'فيديوهات تعليمية لشرح التطبيق'),
          ListTile(
            leading: const Icon(Icons.play_circle_fill, color: AppTheme.azureBlue, size: 36),
            title: const Text('خطوات إدخال القياسات الحيوية'),
            subtitle: const Text('دقيقة و نصف • يوتيوب'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_fill, color: AppTheme.azureBlue, size: 36),
            title: const Text('كيفية إدارة إعدادات الأمان الخاصة بك'),
            subtitle: const Text('دقيقتان • يوتيوب'),
            onTap: () {},
          ),
          const Divider(height: 48),

          _buildSectionHeader(context, 'تواصل مع فريق الدعم'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email, color: AppTheme.emeraldGreen),
                  title: const Text('الدعم عبر البريد الإلكتروني'),
                  subtitle: const Text('support@healthycare.ai'),
                  trailing: const Icon(Icons.send, size: 16),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.headset_mic, color: AppTheme.azureBlue),
                  title: const Text('الدعم المباشر (Phone Support)'),
                  subtitle: const Text('+967 770 000 000'),
                  trailing: const Icon(Icons.call, size: 16),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          answer,
          style: const TextStyle(height: 1.5, color: AppTheme.subtitleColor),
        ),
      ],
    );
  }
}
