import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../providers/ai_report_provider.dart' as import_ai_report;

class EarlyWarningAlertsScreen extends StatelessWidget {
  const EarlyWarningAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'تفاصيل التنبيه المبكر',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSeverityIndicator(context, 'Medium'),
            const SizedBox(height: 24),
            _buildAlertMessage(context),
            const SizedBox(height: 32),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSeverityIndicator(BuildContext context, String severity) {
    Color severityColor;
    String severityLabel;

    switch (severity.toLowerCase()) {
      case 'high':
        severityColor = AppTheme.softCrimson;
        severityLabel = 'خطورة عالية';
        break;
      case 'medium':
        severityColor = Colors.orange;
        severityLabel = 'خطورة متوسطة';
        break;
      case 'low':
      default:
        severityColor = AppTheme.emeraldGreen;
        severityLabel = 'تنبيه عادي';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      decoration: BoxDecoration(
        color: severityColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: severityColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.warning_amber, color: severityColor),
          const SizedBox(width: 12),
          Text(
            severityLabel,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: severityColor,
                  fontSize: 18,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertMessage(BuildContext context) {
    return MedicalCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نمط غير طبيعي في مستوى السكر',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: AppTheme.subtitleColor),
              const SizedBox(width: 8),
              Text(
                'تم الاكتشاف: اليوم، الساعة 8:00 صباحاً',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const Divider(height: 32),
          Text(
            'التفسير',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'لوحظ ارتفاع مستمر والتذبذب في قراءات مستوى السكر في الدم على مدار الأيام الثلاثة الماضية متجاوزاً المعدلات المعتادة لك.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
          Text(
            'الإجراء الموصى به',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.azureBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.azureBlue.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_outline, color: AppTheme.azureBlue),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'يرجى مراجعة طبيبك المعالج لمناقشة هذه القراءات وضبط الجرعات إذا لزم الأمر.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showConsultationDialog(BuildContext context) {
    String selectedUnit = 'ساعات';
    final TextEditingController durationController = TextEditingController(text: '24');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.health_and_safety, color: AppTheme.softCrimson),
                  SizedBox(width: 8),
                  Text('استشارة طبية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.softCrimson.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.softCrimson.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppTheme.softCrimson, size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'هذا الإجراء مخصص لأغراض الاستشارة الطبية فقط، وليس للمشاركة العامة. سيتم مشاركة التقرير التحليلي الشامل لحالتك للتقييم الطبي.',
                            style: TextStyle(
                              color: AppTheme.softCrimson.withValues(alpha: 0.8),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('اختر مدة صلاحية الرابط:', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: durationController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: selectedUnit,
                              items: ['دقائق', 'ساعات', 'أيام'].map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                if (newValue != null) setState(() => selectedUnit = newValue);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء', style: TextStyle(color: AppTheme.subtitleColor)),
                ),
                  ElevatedButton(
                  onPressed: () {
                    final int val = int.tryParse(durationController.text) ?? 24;
                    int multiplier = 3600;
                    if (selectedUnit == 'دقائق') multiplier = 60;
                    if (selectedUnit == 'أيام') multiplier = 86400;
                    
                    // Retrieve full comprehensive report and summary
                    final aiReport = context.read<import_ai_report.AiReportProvider>();
                    final String fullReport = aiReport.aiNotes;
                    final String summary = aiReport.recentSummary;
                    
                    Navigator.pop(context); // close dialog
                    context.push('/share_generation', extra: {
                      'durationSeconds': val * multiplier,
                      'isConsultation': true,
                      'departments': ['all'], 
                      'report': fullReport,
                      'summary': summary,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.softCrimson,
                    foregroundColor: AppTheme.pureWhite,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('متابعة لإنشاء الرابط', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _showConsultationDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.softCrimson,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('استشارة طبيب (مشاركة البيانات)'),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              // Mark as read and go back
              context.pop();
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('فهمت / إغلاق التنبيه'),
          ),
        ),
      ],
    );
  }
}
