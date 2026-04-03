import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/bottom_nav_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/alerts_provider.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';

class AiAnalyticsTabScreen extends StatelessWidget {
  const AiAnalyticsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'التحليلات و الروى',
        hasNotification: true,
      ),
      body: Consumer<MeasurementsProvider>(
        builder: (context, provider, child) {
          final allMeasurements = provider.allMeasurements;
          return SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDisclaimerBanner(context),
                const SizedBox(height: 16),
                _buildLastUpdateText(context),
                const SizedBox(height: 24),
                _buildActionButtons(context),
                const SizedBox(height: 24),
                _buildHealthSummaries(context, allMeasurements),
                const SizedBox(height: 24),
                _buildMonitoringTrends(context, allMeasurements),
                const SizedBox(height: 24),
                _buildActiveAlerts(context),
                const SizedBox(height: 24),
                _buildLifestyleRecommendations(context),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
      extendBody: true,
      bottomNavigationBar: const BottomNavBar(currentIndex: 4),
    );
  }

  // Calculator Logic
  Map<String, dynamic> _calculateAverages(
      List<BiometricReadingModel> all, DateTime start, DateTime end) {
    int bpCount = 0, sysSum = 0, diaSum = 0;
    int sugarCount = 0, sugarSum = 0;

    for (var m in all) {
      DateTime dt = m['timestamp'];
      if (dt.isAfter(start) && dt.isBefore(end)) {
        if (m.type == 'ضغط الدم') {
          final val = m.value.toString().replaceAll(' mmHg', '').split('/');
          if (val.length == 2) {
            sysSum += int.tryParse(val[0].trim()) ?? 0;
            diaSum += int.tryParse(val[1].trim()) ?? 0;
            bpCount++;
          }
        } else if (m.type == 'السكر') {
          final val = m.value.toString().replaceAll(' mg/dL', '').trim();
          sugarSum += int.tryParse(val) ?? 0;
          sugarCount++;
        }
      }
    }
    return {
      'avgSys': bpCount > 0 ? (sysSum / bpCount).round() : 0,
      'avgDia': bpCount > 0 ? (diaSum / bpCount).round() : 0,
      'avgSugar': sugarCount > 0 ? (sugarSum / sugarCount).round() : 0,
      'bpCount': bpCount,
      'sugarCount': sugarCount,
    };
  }

  String _getTrend(int current, int prev, int threshold) {
    if (current == 0 || prev == 0) {
      return 'غير متوفر'; // Not enough data spanning comparison window
    }
    if (current > prev + threshold) {
      return 'في ارتفاع';
    }
    if (current < prev - threshold) {
      return 'في انخفاض';
    }
    return 'مستقر';
  }

  Map<String, dynamic> _analyzePeriod(
      List<BiometricReadingModel> all, int days) {
    final now = DateTime.now();
    final currentEnd = now;
    final currentStart = now.subtract(Duration(days: days));
    final prevEnd = currentStart;
    final prevStart = prevEnd.subtract(Duration(days: days));

    final current = _calculateAverages(all, currentStart, currentEnd);
    final previous = _calculateAverages(all, prevStart, prevEnd);

    String bpTrend = _getTrend(current['avgSys'], previous['avgSys'], 5);
    String sugarTrend =
        _getTrend(current['avgSugar'], previous['avgSugar'], 10);

    String status = 'مستقر';
    Color color = AppTheme.emeraldGreen;

    bool isBpWorsening = bpTrend == 'في ارتفاع';
    bool isSugarWorsening = sugarTrend == 'في ارتفاع';
    bool isBpImproving = bpTrend == 'في انخفاض';
    bool isSugarImproving = sugarTrend == 'في انخفاض';

    if (isBpWorsening || isSugarWorsening) {
      status = 'يحتاج متابعة';
      color = Colors.orange;
    } else if (isBpImproving || isSugarImproving) {
      status = 'تحسن تدريجي';
      color = AppTheme.azureBlue;
    } else if (bpTrend == 'غير متوفر' && sugarTrend == 'غير متوفر') {
      status = 'بيانات غير كافية';
      color = AppTheme.subtitleColor;
    }

    return {
      'status': status,
      'color': color,
      'bpTrend': bpTrend,
      'sugarTrend': sugarTrend,
      'currentSys': current['avgSys'],
      'prevSys': previous['avgSys'],
      'currentSugar': current['avgSugar'],
      'prevSugar': previous['avgSugar'],
    };
  }

  Widget _buildDisclaimerBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'إخلاء مسؤولية: هذه الرؤى والتحليلات مولدة بواسطة أنظمة الذكاء الاصطناعي ولا تغني عن الاستشارة الطبية المتخصصة.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.orange[800],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdateText(BuildContext context) {
    return Text(
      'آخر تحديث للتحليل: منذ ساعتين',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.subtitleColor,
            fontStyle: FontStyle.italic,
          ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => context.push('/ai_report'),
            icon: const Icon(Icons.analytics),
            label: const Text('التقرير التحليلي'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.azureBlue,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/alert_history'),
            icon: const Icon(Icons.history),
            label: const Text('سجل التنبيهات'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.azureBlue,
              side: const BorderSide(color: AppTheme.azureBlue),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthSummaries(
      BuildContext context, List<BiometricReadingModel> allMeasurements) {
    final weekly = _analyzePeriod(allMeasurements, 7);
    final monthly = _analyzePeriod(allMeasurements, 30);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ملخصات الصحة الشاملة',
          style:
              Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                context,
                'الملخص الأسبوعي\n(مقارنة بالأسبوع الماضي)',
                weekly['status'],
                Icons.calendar_view_week,
                weekly['color'],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryCard(
                context,
                'الملخص الشهري\n(مقارنة بالشهر الماضي)',
                monthly['status'],
                Icons.calendar_month,
                monthly['color'],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String status,
    IconData icon,
    Color color,
  ) {
    return MedicalCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style:
                Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMonitoringTrends(
      BuildContext context, List<BiometricReadingModel> allMeasurements) {
    final weekly = _analyzePeriod(allMeasurements, 7);
    String bpTrend = weekly['bpTrend'];
    String sugarTrend = weekly['sugarTrend'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مراقبة التغيرات (النمط الأسبوعي)',
          style:
              Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        _buildTrendTile(
          context,
          'ضغط الدم',
          bpTrend,
          weekly['currentSys'] > 0 && weekly['prevSys'] > 0
              ? 'متوسط الانقباضي الحالي: ${weekly['currentSys']} (السابق: ${weekly['prevSys']})'
              : 'بيانات غير كافية للمقارنة في هذه الفترة',
          Icons.favorite,
        ),
        const SizedBox(height: 12),
        _buildTrendTile(
          context,
          'مستوى السكر',
          sugarTrend,
          weekly['currentSugar'] > 0 && weekly['prevSugar'] > 0
              ? 'متوسط السكر الحالي: ${weekly['currentSugar']} (السابق: ${weekly['prevSugar']})'
              : 'بيانات غير كافية للمقارنة في هذه الفترة',
          Icons.water_drop,
        ),
      ],
    );
  }

  Widget _buildTrendTile(BuildContext context, String title, String trendStatus,
      String detailText, IconData icon) {
    Color statusColor = AppTheme.subtitleColor;
    IconData trendIcon = Icons.horizontal_rule;

    if (trendStatus == 'في ارتفاع') {
      statusColor = AppTheme.softCrimson;
      trendIcon = Icons.trending_up;
    } else if (trendStatus == 'في انخفاض') {
      statusColor = AppTheme.emeraldGreen;
      trendIcon = Icons.trending_down;
    } else if (trendStatus == 'مستقر') {
      statusColor = AppTheme.azureBlue;
      trendIcon = Icons.trending_flat;
    }

    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: statusColor.withValues(alpha: 0.1),
            child: Icon(icon, color: statusColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Text(
                          trendStatus,
                          style: TextStyle(
                              color: statusColor, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        Icon(trendIcon, color: statusColor, size: 18),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  detailText,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.subtitleColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveAlerts(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'تنبيهات غير طبيعية',
              style: Theme.of(context)
                  .textTheme
                  .displayLarge
                  ?.copyWith(fontSize: 20),
            ),
            TextButton(
              onPressed: () => context.push('/alert_history'),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Consumer<AlertsProvider>(
          builder: (context, alertsProvider, child) {
            final latestAlert = alertsProvider.allAlerts.firstOrNull;

            if (latestAlert == null) {
              return MedicalCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: AppTheme.emeraldGreen, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'لا توجد تنبيهات غير طبيعية حالياً. جميع مؤشراتك تبدو مستقرة.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }

            final severity = latestAlert['severity'] ?? 'Medium';
            Color severityColor = Colors.orange;
            IconData severityIcon = Icons.warning_amber;

            if (severity == 'High') {
              severityColor = AppTheme.softCrimson;
              severityIcon = Icons.error_outline;
            } else if (severity == 'Low') {
              severityColor = AppTheme.emeraldGreen;
              severityIcon = Icons.info_outline;
            }

            return MedicalCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: severityColor.withValues(alpha: 0.1),
                  child: Icon(severityIcon, color: severityColor),
                ),
                title: Text(latestAlert['type'] ?? 'تنبيه صحي'),
                subtitle: Text(
                  severity == 'High'
                      ? 'عالي الخطر'
                      : (severity == 'Medium' ? 'متوسط الخطر' : 'منخفض الخطر'),
                  style: TextStyle(
                      color: severityColor, fontWeight: FontWeight.bold),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  context.push('/early_alert_details', extra: latestAlert);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLifestyleRecommendations(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'توصيات نمط الحياة',
          style:
              Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        _buildRecommendationCard(context, 'زيادة النشاط البدني اليومي',
            'عالي الأهمية', Icons.warning_amber, Colors.orange),
        const SizedBox(height: 12),
        _buildRecommendationCard(context, 'تحسين جودة وساعات النوم',
            'متوسط الأهمية', Icons.info_outline, AppTheme.azureBlue),
      ],
    );
  }

  Widget _buildRecommendationCard(BuildContext context, String title,
      String status, IconData statusIcon, Color statusColor) {
    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: InkWell(
        onTap: () => context.push('/recommendation_detail'),
        child: Row(
          children: [
            Icon(statusIcon, color: statusColor, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
