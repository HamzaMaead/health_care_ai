import 'package:flutter/material.dart';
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
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'الزيارات الطبية المسجلة',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.medical_services, color: AppTheme.azureBlue),
            ],
          ),
          const SizedBox(height: 16),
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
                              child: AddVisitScreen(
                                isEditing: true,
                                initialData: {
                                  'id': id,
                                  'reasonForVisit': reasonForVisit,
                                  'date': date,
                                  'doctorName': doctor,
                                  'diagnosis': diagnosis,
                                  'treatment': treatment,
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddVisitScreen(),
                ),
              );
            },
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

