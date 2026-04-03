import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/bottom_nav_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/widgets/emergency_floating_button.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../analytics/providers/ai_insights_provider.dart';

/// شاشة لوحة التحكم الرئيسية (Dashboard)
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  /// بناء كامل واجهة الشاشة (UI) متضمنة الشريط العلوي، القائمة الجانبية، المحتوى، والشريط السفلي
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBar(
        title: 'لوحة التحكم الرئيسية',
        hasNotification: true,
        additionalActions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => context.push('/share_patient_data'),
            tooltip: 'مشاركة البيانات الطبية',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.azureBlue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.health_and_safety,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'لوحة التحكم',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.manage_accounts,
                color: AppTheme.azureBlue,
              ),
              title: const Text('إدارة الملفات الصحية'),
              onTap: () {
                Navigator.pop(context);
                context.push('/profiles');
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 24),
            _buildQuickActionsGrid(context),
            const SizedBox(height: 24),
            _buildAiAlertBanner(context),
            const SizedBox(height: 24),
            _buildTodaySummary(context),
          ],
        ),
      ),
      floatingActionButton: const EmergencyFloatingButton(),
      extendBody: true,
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }

  /// بناء قسم الترحيب وعرض بيانات المستخدم الحالي (مثل الاسم والدور)
  Widget _buildProfileHeader(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>().currentProfile;
    final fullName = authProvider.currentUser?.name ?? 'مستخدم';
    final firstName = fullName.split(' ').first;
    final isRoleDoctor = authProvider.currentUserRole == 'doctor';

    return MedicalCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.1),
            child: const Icon(
              Icons.person,
              size: 40,
              color: AppTheme.azureBlue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRoleDoctor ? 'مرحباً، $firstName.' : 'مرحباً، $firstName.',
                  style: Theme.of(
                    context,
                  ).textTheme.displayLarge?.copyWith(fontSize: 22),
                ),
                Text(
                  profile?.relationship == 'شخصي'
                      ? 'ملف شخصي (أنا)'
                      : (profile?.relationship ?? 'ملف شخصي (أنا)'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: AppTheme.subtitleColor),
            color: AppTheme.azureBlue,
            tooltip: 'الإعدادات والخصوصية',
            onPressed: () => context.push('/settings/menu'),
          ),
        ],
      ),
    );
  }

  /// بناء شبكة الإجراءات السريعة (Quick Actions) كإضافة قراءة وعرض السجل وغيرها
  Widget _buildQuickActionsGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildActionCard(
          context,
          'إضافة قراءة',
          'إضافة قياس',
          Icons.add_task,
          AppTheme.azureBlue,
          onTap: () => context.push('/add_reading'),
        ),
        _buildActionCard(
          context,
          'عرض السجل',
          'تاريخ القياسات',
          Icons.assignment,
          Colors.orange,
          onTap: () => context.push('/dashboard_action_history'),
        ),
        _buildActionCard(
          context,
          'التذكيرات القادمة',
          'التنبيهات المجدولة',
          Icons.notifications_active,
          Colors.amber,
          onTap: () => context.push('/upcoming_reading_reminders'),
        ),
        _buildActionCard(
          context,
          'آخر القياسات',
          'عرض التحليلات',
          Icons.analytics,
          Colors.purple,
          onTap: () => context.push('/last_measurements'),
        ),
        _buildActionCard(
          context,
          'استشارة طبيب',
          'تواصل مع الأطباء',
          Icons.medical_services_outlined,
          AppTheme.emeraldGreen,
          onTap: () => context.push('/doctors'),
        ),
        _buildActionCard(
          context,
          'استشاراتي',
          'سجل المحادثات',
          Icons.chat_bubble_outline,
          AppTheme.azureBlue,
          onTap: () => context.push('/chat_inbox'),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor, {
    VoidCallback? onTap,
  }) {
    return MedicalCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap ?? () {},
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: iconColor),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// بناء مساحة لعرض التنبيهات الذكية (يتم توليدها عبر الذكاء الاصطناعي بناءً على القراءات)
  Widget _buildAiAlertBanner(BuildContext context) {
    return Consumer<AiInsightsProvider>(
      builder: (context, aiProvider, child) {
        if (aiProvider.isAiThinking) {
          return Container(
            decoration: BoxDecoration(
              color: AppTheme.azureBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.subtitleColor.withValues(alpha: 0.2)),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 16),
                Text(
                  'الذكاء الاصطناعي يحلل بياناتك...',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.subtitleColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          );
        }

        final insight = aiProvider.latestInsight;
        if (insight == null) {
          return const SizedBox.shrink(); // Hide if no AI insight available
        }

        Color getSeverityColor() {
          switch (insight.severityLevel) {
            case 'critical':
              return AppTheme.softCrimson;
            case 'high':
              return Colors.orange;
            case 'medium':
              return Colors.amber;
            case 'low':
            default:
              return AppTheme.azureBlue;
          }
        }

        final severityColor = getSeverityColor();

        return Container(
          decoration: BoxDecoration(
            color: severityColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: severityColor.withValues(alpha: 0.5)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: severityColor),
                  const SizedBox(width: 8),
                  Text(
                    'نصيحة الذكاء الاصطناعي',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18, color: severityColor),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                insight.summary,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                insight.recommendation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              if (insight.severityLevel == 'critical' || insight.severityLevel == 'high')
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: severityColor),
                    onPressed: () => context.push('/ai_report'), // Navigate to detailed reports
                    child: const Text('المزيد من التفاصيل', style: TextStyle(color: Colors.white)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// عرض ملخص سريع لآخر القياسات الحيوية لليوم (الضغط، السكري، والحرارة)
  Widget _buildTodaySummary(BuildContext context) {
    final provider = context.watch<MeasurementsProvider>();
    final bp = provider.latestBloodPressure;
    final sugar = provider.latestSugar;
    final temp = provider.latestTemperature;

    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ملخص اليوم',
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildVitalsBox(
                  context,
                  bp?.value ?? '--',
                  'الضغط',
                  Icons.favorite_border,
                  AppTheme.emeraldGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildVitalsBox(
                  context,
                  sugar?.value ?? '--',
                  'نسبة السكري',
                  Icons.water_drop,
                  AppTheme.softCrimson,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildVitalsBox(
                  context,
                  temp?.value ?? '--',
                  'درجة الحرارة',
                  Icons.thermostat,
                  AppTheme.subtitleColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVitalsBox(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
