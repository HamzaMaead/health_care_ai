import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../pages/add_diagnosis_screen.dart';
import 'health_record_card.dart';

class DiagnosesTabWidget extends StatelessWidget {
  const DiagnosesTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('diagnoses');

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'التشخيصات الدائمة',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.local_hospital, color: AppTheme.subtitleColor),
            ],
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            const Center(child: Text('لا توجد تشخيصات مسجلة'))
          else
            ...records.map((record) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _buildDiagnosisCard(
                context: context,
                id: record['id'] ?? '',
                title: record['title'] ?? '',
                date: record['subtitle'] ?? record['timestamp']?.toString().substring(0, 16) ?? '',
                doctor: record['doctor'] ?? 'غير محدد',
                status: record['status'] ?? 'مستقرة',
                notes: record['notes'] ?? '',
                statusColor: record['status'] == 'حرجة' ? Colors.red : AppTheme.emeraldGreen,
                iconEmoji: record['iconEmoji'] ?? '📋',
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/add_diagnosis'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة تشخيص جديد'),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosisCard({
    required BuildContext context,
    required String id,
    required String title,
    required String date,
    required String doctor,
    required String status,
    required String notes,
    required Color statusColor,
    required String iconEmoji,
  }) {
    return HealthRecordCard(
      title: title,
      subtitle: date,
      status: status,
      statusColor: statusColor,
      iconEmoji: iconEmoji,
      details: {
        'تاريخ التشخيص': date,
        'الطبيب المعالج': doctor,
        'الملاحظات': notes,
      },
      onEdit: () {
        showDialog(
          context: context,
          builder: (context) {
            return Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                  ),
                  child: AddDiagnosisScreen(
                    isEditing: true,
                    initialData: {
                      'id': id,
                      'title': title,
                      'date': date,
                      'doctor': doctor,
                      'status': status,
                      'notes': notes,
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
      onDelete: () {
        context.read<HealthRecordProvider>().deleteRecord('diagnoses', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف التشخيص بنجاح')),
        );
      },
    );
  }
}
