import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/add_medication_screen.dart';
import 'health_record_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class MedicationsTabWidget extends StatelessWidget {
  const MedicationsTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('medications');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120), // Exact height of BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty)
            const Center(child: Text('لا توجد أدوية مسجلة'))
          else
            ...records.map((record) {
              final status = record['status'] ?? 'نشط';
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildMedicationCard(
                  context: context,
                  id: record['id'] ?? '',
                  title: record['title'] ?? '',
                  dosage: record['dosage'] ?? '',
                  frequency: record['frequency'] ?? '',
                  startDate: record['startDate'] ?? '',
                  endDate: record['endDate'] ?? 'مستمر',
                  doctor: record['doctor'] ?? 'غير محدد',
                  notes: record['notes'] ?? '',
                  status: status,
                  statusColor: _getStatusColor(status),
                  iconEmoji: '💊',
                  type: record['type'] ?? 'أقراص',
                ),
              );
            }),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/add_medication'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة دواء جديد'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'نشط':
        return AppTheme.emeraldGreen;
      case 'مكتمل':
        return Colors.grey;
      case 'متوقف مؤقتاً':
        return Colors.orange;
      default:
        return AppTheme.emeraldGreen;
    }
  }

  Widget _buildMedicationCard({
    required BuildContext context,
    required String id,
    required String title,
    required String dosage,
    required String frequency,
    required String startDate,
    required String endDate,
    required String doctor,
    required String notes,
    required String status,
    required Color statusColor,
    required String iconEmoji,
    required String type,
  }) {
    return HealthRecordCard(
      title: title,
      subtitle: frequency,
      status: status,
      statusColor: statusColor,
      iconEmoji: iconEmoji,
      details: {
        'الجرعة': dosage,
        'التكرار': frequency,
        'تاريخ البدء': startDate,
        'تاريخ الانتهاء': endDate,
        'الطبيب الواصف': doctor,
        'ملاحظات': notes,
      },
      onEdit: () {
        context.push('/add_medication', extra: {
          'isEditing': true,
          'initialData': {
            'id': id,
            'name': title,
            'dosage': dosage,
            'frequency': frequency,
            'startDate': startDate,
            'endDate': endDate,
            'doctor': doctor,
            'notes': notes,
            'status': status,
            'type': type,
          },
        });
      },
      onDelete: () {
        context.read<HealthRecordProvider>().deleteRecord('medications', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الدواء بنجاح')),
        );
      },
    );
  }
}
