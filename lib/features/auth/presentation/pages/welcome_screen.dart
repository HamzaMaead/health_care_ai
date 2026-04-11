import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 48), // Adjust for padding
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(),
                      const Icon(Icons.monitor_heart, size: 120, color: AppTheme.azureBlue),
                      const SizedBox(height: 40),
                      Text(
                        'مرحباً بك في Healthy Care AI',
                        style: Theme.of(context).textTheme.displayLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'السجل الصحي الموحد لإدارة الأمراض المزمنة بنظام ذكي متكامل يوفر لك ولطبيبك العناية المثلى.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () => context.push('/login'),
                        child: const Text('تسجيل الدخول'),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () {
                          context.push('/login'); 
                        },
                        child: const Text('إنشاء حساب جديد'),
                      ),
                      const SizedBox(height: 32),
                      GestureDetector(
                        onTap: () {
                          // Open privacy policy
                        },
                        child: Text(
                          'سياسة الخصوصية وشروط الاستخدام',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.azureBlue,
                            decoration: TextDecoration.underline,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
