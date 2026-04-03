import 'package:flutter/material.dart';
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
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'قائمة الأدوية الحالية',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Text('💊', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            const Center(child: Text('لا توجد أدوية مسجلة'))
          else
            ...records.map((record) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _buildMedicationCard(
                context: context,
                id: record['id'] ?? '',
                title: record['title'] ?? '',
                dosage: record['subtitle'] ?? '',
                frequency: record['status'] ?? '',
                startDate: record['startDate'] ?? '',
                endDate: record['endDate'] ?? 'مستمر',
                doctor: record['doctor'] ?? 'غير محدد',
                notes: record['notes'] ?? '',
                status: 'نشط',
                statusColor: AppTheme.emeraldGreen,
                iconEmoji: '💊',
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddMedicationScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة دواء جديد'),
          ),
        ],
      ),
    );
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
                  child: AddMedicationScreen(
                    isEditing: true,
                    initialData: {
                      'id': id,
                      'title': title,
                      'dosage': dosage,
                      'frequency': frequency,
                      'startDate': startDate,
                      'endDate': endDate,
                      'doctor': doctor,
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
        context.read<HealthRecordProvider>().deleteRecord('medications', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الدواء بنجاح')),
        );
      },
    );
  }
}
