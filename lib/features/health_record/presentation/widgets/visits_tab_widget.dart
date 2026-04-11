import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/add_visit_screen.dart';
import 'health_record_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class VisitsTabWidget extends StatelessWidget {
  const VisitsTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('visits');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 160), // Clear 120px BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty)
            const Center(child: Text('لا توجد زيارات مسجلة'))
          else
            ...records.map((record) {
              final id = record['id'] ?? '';
              final reasonForVisit = record['title'] ?? '';
              final date = record['subtitle'] ?? '';
              final doctor = record['doctorName'] ?? '';
              final diagnosis = record['diagnosis'] ?? '';
              final treatment = record['treatment'] ?? '';
              final notes = record['notes'] ?? '';

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: HealthRecordCard(
                  title: reasonForVisit,
                  subtitle: date,
                  status: record['status'] ?? 'مكتملة',
                  statusColor: AppTheme.emeraldGreen,
                  icon: Icons.medical_services_outlined,
                  iconColor: Colors.teal,
                  details: {
                    'تاريخ الزيارة': date,
                    'الطبيب': doctor,
                    if (diagnosis.isNotEmpty) 'التشخيص': diagnosis,
                    if (treatment.isNotEmpty) 'خطة العلاج': treatment,
                    if (notes.isNotEmpty) 'ملاحظات': notes,
                  },
                  onEdit: () {
                    context.push('/add_visit', extra: {
                      'isEditing': true,
                      'initialData': {
                        'id': id,
                        'reasonForVisit': reasonForVisit,
                        'date': date,
                        'doctorName': doctor,
                        'diagnosis': diagnosis,
                        'treatment': treatment,
                        'notes': notes,
                      },
                    });
                  },
                  onDelete: () {
                    context.read<HealthRecordProvider>().deleteRecord('visits', id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حذف الزيارة بنجاح')),
                    );
                  },
                ),
              );
            }),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/add_visit'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة زيارة طبية جديدة'),
          ),
        ],
      ),
    );
  }
}

