import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 160), // Clear 120px BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty)
            const Center(child: Text('لا توجد عمليات جراحية مسجلة'))
          else
            ...records.map((record) {
              final id = record['id'] ?? '';
              final procedureName = record['title'] ?? '';
              final date = record['subtitle'] ?? '';
              final surgeonName = record['surgeonName'] ?? '';
              final notes = record['notes'] ?? '';

              final hospital = record['hospital'] ?? '';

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
                    if (hospital.isNotEmpty) 'المستشفى / المركز': hospital,
                    if (notes.isNotEmpty) 'ملاحظات': notes,
                  },
                  onEdit: () {
                    context.push('/add_surgery', extra: {
                      'isEditing': true,
                      'initialData': {
                        'id': id,
                        'procedureName': procedureName,
                        'date': date,
                        'surgeonName': surgeonName,
                        'hospital': hospital,
                        'notes': notes,
                      },
                    });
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
            onPressed: () => context.push('/add_surgery'),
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

