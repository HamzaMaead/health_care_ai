import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class EarlyAlertDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> alertData;
  const EarlyAlertDetailsScreen({super.key, required this.alertData});

  @override
  Widget build(BuildContext context) {
    final title = alertData['type'] ?? 'تنبيه صحي';
    final severity = alertData['severity'] ?? 'Medium';
    final date = alertData['timestamp'] != null ? DateTime.parse(alertData['timestamp'].toString()) : null;
    final summary = alertData['summary'] ?? '';
    final explanation = alertData['explanation'] ?? '';
    final action = alertData['action'] ?? '';

    Color severityColor = Colors.orange;
    IconData severityIcon = Icons.warning_amber;
    String riskLevel = 'متوسط';

    if (severity == 'High') {
      severityColor = AppTheme.softCrimson;
      severityIcon = Icons.error_outline;
      riskLevel = 'عالي الخطر';
    } else if (severity == 'Low') {
      severityColor = AppTheme.emeraldGreen;
      severityIcon = Icons.info_outline;
      riskLevel = 'منخفض الخطر';
    }

    String timeStr = '';
    if (date != null) {
      final hour12 = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
      final amPm = date.hour >= 12 ? 'مساءً' : 'صباحاً';
      final minuteStr = date.minute.toString().padLeft(2, '0');
      timeStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}  $hour12:$minuteStr $amPm';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل التنبيه المبكر'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MedicalCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: severityColor.withValues(alpha: 0.1),
                    child: Icon(severityIcon, color: severityColor, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: severityColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'مستوى الخطر: $riskLevel',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    timeStr,
                    style: TextStyle(color: AppTheme.subtitleColor, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('الخلاصة المستخرجة من التقرير التحليلي', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            MedicalCard(
              padding: const EdgeInsets.all(16),
              child: Text(summary.isNotEmpty ? summary : 'لا يوجد ملخص מتاح.'),
            ),
            const SizedBox(height: 16),
            Text('تفسير الذكاء الاصطناعي للمشكلة', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            MedicalCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                explanation.isNotEmpty ? explanation : 'لم يتم العثور على تفسير إضافي.',
                style: const TextStyle(height: 1.5),
              ),
            ),
            const SizedBox(height: 16),
            Text('الإجراء الموصى به', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            MedicalCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.medical_services, color: AppTheme.azureBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      action.isNotEmpty ? action : 'يرجى مراجعة الطبيب المتابع.',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.azureBlue),
                    ),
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
