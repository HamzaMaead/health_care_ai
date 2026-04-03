import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../models/health_insight_model.dart';
import 'package:intl/intl.dart';

class InsightReportScreen extends StatelessWidget {
  final HealthInsightModel insight;

  const InsightReportScreen({super.key, required this.insight});

  @override
  Widget build(BuildContext context) {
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
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm', 'en');

    return Scaffold(
      backgroundColor: AppTheme.pureWhite,
      appBar: AppBar(
        backgroundColor: severityColor,
        title: const Text('تقرير الذكاء الاصطناعي', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: severityColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: severityColor.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.analytics, size: 48, color: severityColor),
                  const SizedBox(height: 8),
                  Text(
                    'مستوى الخطورة: ${insight.severityLevel.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: severityColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تاريخ التقرير: ${dateFormat.format(insight.timestamp)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Summary Section
            Text(
              'التشخيص / الملخص',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.azureBlue,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.lightBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                insight.summary,
                style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 24),

            // Recommendations Section
            Text(
              'التوصيات الطبية بخطة العمل',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.azureBlue,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.azureBlue.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.azureBlue.withValues(alpha: 0.2)),
              ),
              child: Text(
                insight.recommendation,
                style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
