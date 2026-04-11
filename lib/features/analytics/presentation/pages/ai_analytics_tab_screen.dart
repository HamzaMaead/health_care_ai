import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../providers/ai_insights_provider.dart';
import '../../../models/health_insight_model.dart';
import '../../../models/biometric_reading_model.dart';
class AiAnalyticsTabScreen extends StatelessWidget {
  const AiAnalyticsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'التحليلات والرؤى الذكية',
        hasNotification: true,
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
      body: Consumer3<MeasurementsProvider, HealthRecordProvider, AiInsightsProvider>(
        builder: (context, measurementsProvider, healthProvider, aiProvider, child) {
          final allMeasurements = measurementsProvider.allMeasurements;
          final insights = aiProvider.historicalInsights;
          final isThinking = aiProvider.isAiThinking;
          
          String lastUpdateStr = 'لا توجد بيانات حالياً';
          if (allMeasurements.isNotEmpty) {
             final lastDate = allMeasurements.first.timestamp;
             final diff = DateTime.now().difference(lastDate);
             if (diff.inMinutes < 1) {
               lastUpdateStr = 'آخر تحديث: الآن';
             } else if (diff.inMinutes < 60) {
               lastUpdateStr = 'آخر تحديث: منذ ${diff.inMinutes} دقيقة';
             } else if (diff.inHours < 24) {
               lastUpdateStr = 'آخر تحديث: منذ ${diff.inHours} ساعة';
             } else {
               lastUpdateStr = 'آخر تحديث: منذ ${diff.inDays} أيام';
             }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 160.0), // Clear 120px BottomNavBar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDisclaimerBanner(context),
                const SizedBox(height: 16),
                _buildLastUpdateText(context, lastUpdateStr),
                const SizedBox(height: 24),
                _buildActionButtons(context),
                const SizedBox(height: 24),
                _buildHealthSummaries(context, allMeasurements),
                const SizedBox(height: 24),
                _buildMonitoringTrends(context, allMeasurements),
                const SizedBox(height: 24),
                _buildLifestyleRecommendations(context, insights, isThinking),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDisclaimerBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'إخلاء مسؤولية: هذه الرؤى مبرمجة لزيادة الوعي الصحي ولا تغني عن استشارة الطبيب.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.orange[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdateText(BuildContext context, String updateText) {
    return Text(
      updateText,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.subtitleColor, fontStyle: FontStyle.italic),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final aiProvider = context.read<AiInsightsProvider>();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => context.push('/ai_report'),
                icon: const Icon(Icons.analytics),
                label: const Text('التقرير التحليلي الشامل'),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.azureBlue),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push('/alert_history'),
                icon: const Icon(Icons.history),
                label: const Text('سجل التنبيهات'),
                style: OutlinedButton.styleFrom(foregroundColor: AppTheme.azureBlue),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: aiProvider.isAiThinking ? null : () => aiProvider.requestManualRefresh(),
            icon: const Icon(Icons.refresh),
            label: Text(aiProvider.isAiThinking ? 'جاري التحليل...' : 'تحديث التحليل الذكي الآن'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.emeraldGreen,
              side: const BorderSide(color: AppTheme.emeraldGreen),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthSummaries(BuildContext context, List<BiometricReadingModel> all) {
    final measurementsProvider = context.read<MeasurementsProvider>();
    final bpStatus = measurementsProvider.getImprovementStatus('ضغط الدم');
    final sugarStatus = measurementsProvider.getImprovementStatus('السكر');
    final weightStatus = measurementsProvider.getImprovementStatus('الوزن');

    String getStatusText(String status) {
      if (status == 'improved') return 'في تحسن';
      if (status == 'declined') return 'تراجع ملحوظ';
      return 'مستقر';
    }

    Color getStatusColor(String status) {
      if (status == 'improved') return AppTheme.emeraldGreen;
      if (status == 'declined') return AppTheme.softCrimson;
      return AppTheme.azureBlue;
    }

    IconData getStatusIcon(String status) {
      if (status == 'improved') return Icons.trending_up;
      if (status == 'declined') return Icons.trending_down;
      return Icons.trending_flat;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('مؤشرات التحسن الصحي', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            _buildSummaryCard(
              context, 
              'ضغط الدم', 
              getStatusText(bpStatus), 
              getStatusIcon(bpStatus), 
              getStatusColor(bpStatus)
            ),
            _buildSummaryCard(
              context, 
              'مستوى السكر', 
              getStatusText(sugarStatus), 
              getStatusIcon(sugarStatus), 
              getStatusColor(sugarStatus)
            ),
            _buildSummaryCard(
              context, 
              'الوزن المثالي', 
              getStatusText(weightStatus), 
              getStatusIcon(weightStatus), 
              getStatusColor(weightStatus)
            ),
            _buildSummaryCard(
              context, 
              'الالتزام العام', 
              'جيد جداً', 
              Icons.verified, 
              AppTheme.emeraldGreen
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.subtitleColor)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildMonitoringTrends(BuildContext context, List<BiometricReadingModel> all) {
    final abnormalReadings = all.where((m) => m.isAbnormal).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('تنبيهات وملاحظات هامة', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20)),
        const SizedBox(height: 16),
        if (abnormalReadings.isEmpty)
          MedicalCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined, color: AppTheme.emeraldGreen),
                const SizedBox(width: 12),
                Expanded(child: Text('جميع مؤشراتك الحيوية الأخيرة ضمن النطاق الطبيعي.', style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ),
          )
        else
          ...abnormalReadings.take(2).map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: MedicalCard(
              color: AppTheme.softCrimson.withValues(alpha: 0.05),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppTheme.softCrimson),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'قراءة غير طبيعية لـ ${m.type}: ${m.value} في ${m.timestamp.toString().substring(0, 16)}',
                      style: const TextStyle(color: AppTheme.softCrimson, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          )),
      ],
    );
  }

  Widget _buildLifestyleRecommendations(BuildContext context, List<HealthInsightModel> insights, bool isThinking) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('توصيات الذكاء الاصطناعي', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20)),
            if (isThinking)
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          ],
        ),
        const SizedBox(height: 16),
        if (isThinking && insights.isEmpty)
          _buildLoadingCard()
        else if (insights.isEmpty)
          const Text('لا توجد توصيات حالياً. قم بإضافة بيانات طبية لتحليلها.')
        else
          ...insights.map((insight) => _buildRecommendationItem(context, insight)),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return MedicalCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircularProgressIndicator(strokeWidth: 2),
            const SizedBox(width: 16),
            const Text('يتم تحليل بياناتك طبياً الآن...'),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationItem(BuildContext context, HealthInsightModel insight) {
    Color severityColor = AppTheme.azureBlue;
    if (insight.severityLevel == 'high' || insight.severityLevel == 'critical') severityColor = AppTheme.softCrimson;
    if (insight.severityLevel == 'medium') severityColor = Colors.orange;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MedicalCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: severityColor, size: 18),
                const SizedBox(width: 8),
                Text(insight.summary, style: TextStyle(fontWeight: FontWeight.bold, color: severityColor)),
              ],
            ),
            const SizedBox(height: 8),
            Text(insight.recommendation, style: const TextStyle(fontSize: 13, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
