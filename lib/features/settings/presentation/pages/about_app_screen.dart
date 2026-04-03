import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'حول التطبيق',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.azureBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.monitor_heart,
                  size: 60,
                  color: AppTheme.azureBlue,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Healthy Care AI',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 8),
            const Text(
              'الإصدار 1.0.0 (Build 20250315)',
              style: TextStyle(color: AppTheme.subtitleColor, letterSpacing: 1.2),
            ),
            const SizedBox(height: 48),
            
            Text(
              'تطبيق صحي متكامل يعتمد على الذكاء الاصطناعي لتتبع السجلات الصحية للمريض، وتحليل العلامات الحيوية، وتقديم إشعارات ورؤى استباقية لمساعدتك على إدارة صحتك بفعالية وأمان.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 48),
            
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.security, color: AppTheme.azureBlue),
                    title: const Text('سياسة الخصوصية (Privacy Policy)'),
                    trailing: const Icon(Icons.open_in_new, size: 16),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description, color: AppTheme.azureBlue),
                    title: const Text('شروط الاستخدام (Terms of Use)'),
                    trailing: const Icon(Icons.open_in_new, size: 16),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.copyright, color: AppTheme.subtitleColor),
                    title: const Text('حقوق النشر والطبع'),
                    subtitle: const Text('© 2025 Healthy Care AI. جميع الحقوق محفوظة.'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
