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
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120), // Exact height of BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty)
            const Center(child: Text('لا توجد تشخيصات مسجلة'))
          else
            ...records.map((record) {
              final status = record['status'] ?? 'مستقرة';
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildDiagnosisCard(
                  context: context,
                  id: record['id'] ?? '',
                  title: record['title'] ?? '',
                  date: record['subtitle'] ?? 'تاريخ غير محدد',
                  doctor: record['doctor'] ?? 'غير محدد',
                  status: status,
                  notes: record['notes'] ?? '',
                  severity: record['severity'] ?? 'متوسطة',
                  statusColor: _getStatusColor(status),
                  iconEmoji: record['iconEmoji'] ?? '📋',
                ),
              );
            }),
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'حرجة':
        return Colors.red;
      case 'مستقرة':
        return AppTheme.emeraldGreen;
      case 'متعافي':
        return Colors.blue;
      case 'تحت المراقبة':
        return Colors.orange;
      default:
        return AppTheme.emeraldGreen;
    }
  }

  Widget _buildDiagnosisCard({
    required BuildContext context,
    required String id,
    required String title,
    required String date,
    required String doctor,
    required String status,
    required String notes,
    required String severity,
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
        'درجة الخطورة': severity,
        'الطبيب المعالج': doctor,
        if (notes.isNotEmpty) 'الملاحظات': notes,
      },
      onEdit: () {
        context.push('/add_diagnosis', extra: {
          'isEditing': true,
          'initialData': {
            'id': id,
            'title': title,
            'date': date,
            'doctor': doctor,
            'status': status,
            'notes': notes,
            'severity': severity,
          },
        });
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
