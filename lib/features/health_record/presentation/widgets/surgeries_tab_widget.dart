import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/add_surgery_screen.dart';
import 'health_record_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class SurgeriesTabWidget extends StatelessWidget {
  const SurgeriesTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('surgeries');

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'العمليات والإجراءات المسجلة',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.medical_information, color: AppTheme.azureBlue),
            ],
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            const Center(child: Text('لا توجد عمليات جراحية مسجلة'))
          else
            ...records.map((record) {
              final id = record['id'] ?? '';
              final procedureName = record['title'] ?? '';
              final date = record['subtitle'] ?? '';
              final surgeonName = record['surgeonName'] ?? '';
              final notes = record['notes'] ?? '';

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: HealthRecordCard(
                  title: procedureName,
                  subtitle: date,
                  status: record['status'] ?? 'ناجحة',
                  statusColor: AppTheme.emeraldGreen,
                  icon: Icons.local_hospital,
                  iconColor: Colors.orange,
                  details: {
                    'تاريخ العملية': date,
                    if (surgeonName.isNotEmpty) 'الطبيب الجراح': surgeonName,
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
                              child: AddSurgeryScreen(
                                isEditing: true,
                                initialData: {
                                  'id': id,
                                  'procedureName': procedureName,
                                  'date': date,
                                  'surgeonName': surgeonName,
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
                    context.read<HealthRecordProvider>().deleteRecord('surgeries', id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حذف العملية بنجاح')),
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
                  builder: (context) => const AddSurgeryScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة عملية أو إجراء جديد'),
          ),
        ],
      ),
    );
  }
}

