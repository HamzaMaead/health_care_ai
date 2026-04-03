import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/add_vaccination_screen.dart';
import 'health_record_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class VaccinationsTabWidget extends StatelessWidget {
  const VaccinationsTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('vaccinations');

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'سجل التطعيمات والجرعات التنشيطية',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Text('💉', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            const Center(child: Text('لا توجد تطعيمات مسجلة'))
          else
            ...records.map((record) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _buildVaccinationCard(
                context: context,
                id: record['id'] ?? '',
                title: record['title'] ?? '',
                date: record['subtitle'] ?? '',
                lotNumber: record['lotNumber'] ?? '',
                nextDate: record['nextDate'] ?? '',
                status: record['status'] ?? 'مكتمل',
                statusColor: AppTheme.emeraldGreen,
                icon: Icons.check,
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddVaccinationScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة تطعيم جديد'),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinationCard({
    required BuildContext context,
    required String id,
    required String title,
    required String date,
    required String lotNumber,
    required String nextDate,
    required String status,
    required Color statusColor,
    required IconData icon,
    Color iconColor = Colors.black87,
  }) {
    return HealthRecordCard(
      title: title,
      subtitle: date.contains('\n') ? date.split('\n').first : 'تاريخ الجرعة: $date',
      status: status,
      statusColor: statusColor,
      icon: icon,
      iconColor: iconColor,
      details: {
        'تاريخ الجرعة': date,
        if (lotNumber.isNotEmpty) 'رقم التشغيلة': lotNumber,
        if (nextDate.isNotEmpty) 'الجرعة التالية': nextDate,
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
                  child: AddVaccinationScreen(
                    isEditing: true,
                    initialData: {
                      'id': id,
                      'title': title,
                      'date': date,
                      'lotNumber': lotNumber,
                      'nextDate': nextDate,
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
      onDelete: () {
        context.read<HealthRecordProvider>().deleteRecord('vaccinations', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف التطعيم بنجاح')),
        );
      },
    );
  }
}
