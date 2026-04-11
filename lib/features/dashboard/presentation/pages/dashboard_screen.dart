import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';

import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/widgets/emergency_floating_button.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../analytics/providers/ai_insights_provider.dart';
import '../../../models/health_insight_model.dart';

/// شاشة لوحة التحكم الرئيسية (Dashboard)
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // 🛡️ ROLE SECURITY & REDIRECTION:
    // If a doctor somehow lands on the patient dashboard, redirect them.
    if (authProvider.currentUserRole == 'doctor') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/doctor_dashboard');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.azureBlue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    backgroundImage: SafeImage.avatarImage(authProvider.currentUser?.photoUrl),
                    child: authProvider.currentUser?.photoUrl == null || SafeImage.avatarImage(authProvider.currentUser?.photoUrl) == null
                        ? const Icon(
                            Icons.health_and_safety,
                            size: 40,
                            color: Colors.white,
                          )
                        : null,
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
            ListTile(
              leading: const Icon(
                Icons.perm_identity_rounded,
                color: AppTheme.azureBlue,
              ),
              title: const Text('إعدادات الحساب'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/account');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.app_settings_alt,
                color: AppTheme.azureBlue,
              ),
              title: const Text('الاعدادات و الخصوصية'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/menu');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.support_agent,
                color: AppTheme.azureBlue,
              ),
              title: const Text('المساعدة والدعم'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/help_support');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.app_shortcut_rounded,
                color: AppTheme.azureBlue,
              ),
              title: const Text('حول التطبيق'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/about');
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        bottom: false, // Allows body to extend behind the navigation bar
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: 24, // Normal padding
          ),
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
              const SizedBox(height: 24),
              _buildHealthTrends(context),
              const SizedBox(height: 140), // Spacer to allow content to sit ABOVE the 120px bar
            ],
          ),
        ),
      ),
      floatingActionButton: const EmergencyFloatingButton(),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>().currentProfile;

    final fullName =
        profile?.name ?? authProvider.currentUser?.name ?? 'مستخدم';
    final firstName = fullName.split(' ').first;
    final isRoleDoctor = authProvider.currentUserRole == 'doctor';

    return MedicalCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.1),
            backgroundImage: SafeImage.avatarImage(profile?.photoUrl),
            child: profile?.photoUrl == null || SafeImage.avatarImage(profile?.photoUrl) == null
                ? const Icon(
                    Icons.person,
                    size: 40,
                    color: AppTheme.azureBlue,
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRoleDoctor ? 'مرحباً د. $firstName' : 'مرحباً، $firstName',
                  style: Theme.of(
                    context,
                  ).textTheme.displayLarge?.copyWith(fontSize: 22),
                ),
                Text(
                  profile?.relationship ?? 'ملف شخصي (أنا)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            onPressed: () => context.push('/settings/menu'),
          ),
        ],
      ),
    );
  }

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
          'التذكيرات',
          'التنبيهات المجدولة',
          Icons.notifications_active,
          Colors.amber,
          onTap: () => context.push('/upcoming_reading_reminders'),
        ),
        _buildActionCard(
          context,
          'التحليلات الذكية',
          'عرض الرؤى الصحية',
          Icons.auto_awesome,
          Colors.purple,
          onTap: () => context.go('/ai_analytics_tab'),
        ),
        _buildActionCard(
          context,
          'استشارة طبيب',
          'تواصل مع האطباء',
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
      padding: const EdgeInsets.all(8), // Reduced padding
      onTap: onTap ?? () {},
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Use min
        children: [
          Icon(icon, size: 28, color: iconColor), // Slightly smaller icon
          const SizedBox(height: 4),
          FittedBox( // Use FittedBox to scale text if too long
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiAlertBanner(BuildContext context) {
    return Consumer2<AiInsightsProvider, MeasurementsProvider>(
      builder: (context, aiProvider, measurementsProvider, child) {
        final insight = aiProvider.latestInsight;
        final isThinking = aiProvider.isAiThinking;
        final hasMeasurements = measurementsProvider.allMeasurements.isNotEmpty;

        if (isThinking) return _buildThinkingState();
        
        if (insight == null) {
          if (hasMeasurements) {
            // Show a "Stable/Monitoring" state if data exists but no critical AI insight yet
            return _buildStatusBanner(
              context,
              title: 'تحليل الذكاء الاصطناعي',
              summary: 'حالتك الصحية تبدو مستقرة بناءً على آخر القراءات.',
              recommendation: 'استمر في تسجيل قياساتك بانتظام للحصول على رؤى أدق.',
              icon: Icons.check_circle_outline,
              color: AppTheme.emeraldGreen,
            );
          }
          return const SizedBox.shrink();
        }

        return _buildInsightCard(context, insight, isThinking);
      },
    );
  }

  Widget _buildStatusBanner(
    BuildContext context, {
    required String title,
    required String summary,
    required String recommendation,
    required IconData icon,
    required Color color,
    bool isUpdateInProgress = false,
  }) {
    return InkWell(
      onTap: () => context.go('/ai_analytics_tab'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
                if (isUpdateInProgress)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 1.5),
                  ),
                const Icon(Icons.arrow_back_ios_new, size: 14, color: Colors.grey), // Arabic back arrow
              ],
            ),
            const SizedBox(height: 12),
            Text(
              summary,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              recommendation,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (isUpdateInProgress)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'يتم تحديث التحليل بناءً على بياناتك الجديدة...',
                  style: TextStyle(
                    fontSize: 11,
                    color: color.withValues(alpha: 0.7),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildThinkingState() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.azureBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.subtitleColor.withValues(alpha: 0.2),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'الذكاء الاصطناعي يحلل بياناتك الآن لتحديث خطتك العلاجية...',
              style: TextStyle(
                color: AppTheme.subtitleColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(
    BuildContext context,
    HealthInsightModel insight,
    bool isUpdateInProgress,
  ) {
    Color getSeverityColor() {
      switch (insight.severityLevel) {
        case 'critical':
          return AppTheme.softCrimson;
        case 'high':
          return Colors.orange;
        case 'medium':
          return Colors.amber;
        default:
          return AppTheme.azureBlue;
      }
    }

    final severityColor = getSeverityColor();

    return _buildStatusBanner(
      context,
      title: 'توصية طبية ذكية',
      summary: insight.summary,
      recommendation: insight.recommendation,
      icon: Icons.auto_awesome,
      color: severityColor,
      isUpdateInProgress: isUpdateInProgress,
    );
  }

  Widget _buildTodaySummary(BuildContext context) {
    final provider = context.watch<MeasurementsProvider>();
    final bp = provider.latestBloodPressure;
    final sugar = provider.latestSugar;
    final temp = provider.latestTemperature;

    return Column(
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
                'السكري',
                Icons.water_drop,
                AppTheme.softCrimson,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildVitalsBox(
                context,
                temp?.value ?? '--',
                'الحرارة',
                Icons.thermostat,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVitalsBox(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return MedicalCard(
      padding: const EdgeInsets.all(8), // Reduced padding
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20), // Smaller icon
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.displayLarge?.copyWith(fontSize: 16, color: color),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildHealthTrends(BuildContext context) {
    final provider = context.watch<MeasurementsProvider>();
    final allReadings = provider.allMeasurements;

    if (allReadings.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'اتجاهات الحالة الصحية',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
            ),
            TextButton(
              onPressed: () => context.go('/ai_analytics_tab'),
              child: const Text('عرض التفاصيل الذكية', style: TextStyle(color: AppTheme.azureBlue)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTrendChart(
          context,
          title: 'مستوى السكر في الدم',
          type: 'السكر',
          color: AppTheme.softCrimson,
          readings: allReadings.where((r) => r.type == 'السكر').toList(),
        ),
        const SizedBox(height: 16),
        _buildTrendChart(
          context,
          title: 'ضغط الدم (انقباضي)',
          type: 'ضغط الدم',
          color: AppTheme.azureBlue,
          readings: allReadings.where((r) => r.type == 'ضغط الدم').toList(),
          isBloodPressure: true,
        ),
      ],
    );
  }

  Widget _buildTrendChart(
    BuildContext context, {
    required String title,
    required String type,
    required Color color,
    required List<dynamic> readings,
    bool isBloodPressure = false,
  }) {
    if (readings.isEmpty) return const SizedBox.shrink();

    // Take last 7 readings for the trend
    final data = readings.reversed.toList().take(10).toList();
    List<FlSpot> spots = [];

    for (int i = 0; i < data.length; i++) {
      double val = 0;
      if (isBloodPressure) {
        // Parse Systolic from "120/80"
        final parts = data[i].value.toString().split('/');
        val = double.tryParse(parts[0]) ?? 0;
      } else {
        val = double.tryParse(data[i].value.toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
      }
      if (val > 0) spots.add(FlSpot(i.toDouble(), val));
    }

    if (spots.length < 2) return const SizedBox.shrink();

    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
