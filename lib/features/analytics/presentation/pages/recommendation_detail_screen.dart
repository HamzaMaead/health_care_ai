import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';

class RecommendationDetailScreen extends StatelessWidget {
  final Map<String, dynamic> recommendationData;

  const RecommendationDetailScreen({
    super.key,
    this.recommendationData = const <String, dynamic>{},
  });

  @override
  Widget build(BuildContext context) {
    final title = recommendationData['type'] as String? ?? 'زيادة النشاط البدني اليومي';
    final details = recommendationData['detail'] as String? ?? 'يُوصى بإضافة 20-30 دقيقة من المشي السريع يومياً إلى روتينك المعتاد.';
    final reason = recommendationData['reason'] as String? ?? 'تم ملاحظة استقرار في الوزن ولكن مع انخفاض في معدل النشاط البدني المسجل خلال الأسبوعين الماضيين، مما قد يؤثر على مستويات السكر المستهدفة بعد الوجبات.';
    final iconData = recommendationData['statusIcon'] as IconData? ?? Icons.directions_run;
    final iconColor = recommendationData['statusColor'] as Color? ?? AppTheme.azureBlue;
    final metrics = recommendationData['metrics'] as List<BiometricReadingModel>? ?? [
      BiometricReadingModel(id: '1', userId: '', type: 'الوزن', value: '78 kg', isAbnormal: false, timestamp: DateTime.now()),
      BiometricReadingModel(id: '2', userId: '', type: 'الخطوات', value: '4200', isAbnormal: false, timestamp: DateTime.now()),
    ];

    return Scaffold(
      appBar: const MainAppBar(
        title: 'تفاصيل التوصية',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildRecommendationCard(context, title, details, reason, iconData, iconColor),
            const SizedBox(height: 24),
            if (metrics.isNotEmpty) _buildRelatedMetrics(context, metrics),
            const SizedBox(height: 24),
            _buildMedicalWarningBanner(context),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('العودة إلى التحليلات'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(BuildContext context, String title, String details, String reason, IconData icon, Color color) {
    return MedicalCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 22),
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          Text(
            'تفاصيل التوصية',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            details,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
          Text(
            'سبب هذه التوصية (بناءً على تحليلاتك)',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            reason,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedMetrics(BuildContext context, List<BiometricReadingModel> metrics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المقاييس ذات الصلة',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: metrics.map((m) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: m == metrics.first ? 0 : 8.0, left: m == metrics.last ? 0 : 8.0),
                child: _buildMetricBox(context, m.type, m.value, m.type == 'الوزن' ? Icons.monitor_weight : Icons.directions_walk),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMetricBox(BuildContext context, String label, String value, IconData icon) {
    return MedicalCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.subtitleColor, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppTheme.textColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalWarningBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        border: Border.all(color: AppTheme.softCrimson.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.notification_important, color: AppTheme.softCrimson),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'تحذير طبي: هذه التوصيات يتم إنشاؤها تلقائياً بالاعتماد على بياناتك المدخلة، وهي ليست بديلاً عن الاستشارة الطبية المتخصصة. يرجى استشارة طبيبك قبل إجراء أي تغييرات جذرية في النظام الغذائي أو النشاط البدني.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.softCrimson,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
