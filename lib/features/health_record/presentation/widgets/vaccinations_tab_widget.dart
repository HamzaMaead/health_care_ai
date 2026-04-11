import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 160), // Clear 120px BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                doctor: record['doctor'] ?? 'غير محدد',
                status: record['status'] ?? 'مكتمل',
                notes: record['notes'] ?? '',
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/add_vaccination'),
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
    required String doctor,
    required String status,
    required String notes,
  }) {
    return HealthRecordCard(
      title: title,
      subtitle: date,
      status: status,
      statusColor: AppTheme.azureBlue,
      icon: Icons.vaccines,
      iconColor: AppTheme.azureBlue,
      details: {
        'تاريخ الجرعة': date,
        if (lotNumber.isNotEmpty) 'رقم التشغيلة (Batch)': lotNumber,
        if (nextDate.isNotEmpty) 'الجرعة التالية': nextDate,
        'الطبيب/الممرض': doctor,
        if (notes.isNotEmpty) 'ملاحظات': notes,
      },
      onEdit: () {
        context.push('/add_vaccination', extra: {
          'isEditing': true,
          'initialData': {
            'id': id,
            'title': title,
            'date': date,
            'lotNumber': lotNumber,
            'nextDate': nextDate,
            'doctor': doctor,
            'notes': notes,
          },
        });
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
